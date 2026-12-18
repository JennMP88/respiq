from datetime import datetime, timezone
import json
import os
import socket
import time
import urllib.error
import urllib.request

API_KEY = os.environ["GEMINI_API_KEY"]
MODEL = os.environ.get("GEMINI_MODEL", "gemini-3.5-flash-lite")
URL = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent?key={API_KEY}"

BATCHES = [
    ("Oxygen Therapy & Medical Gases", 5),
    ("Oxygen Therapy & Medical Gases", 5),
    ("ABG Interpretation & Clinical Assessment", 5),
    ("ABG Interpretation & Clinical Assessment", 5),
    ("Mechanical Ventilation", 5),
    ("Mechanical Ventilation", 5),
    ("Airway Management, Equipment & Pharmacology", 5),
    ("Airway Management, Equipment & Pharmacology", 5),
]

all_questions = []
next_id = 1

for i, (topic, count) in enumerate(BATCHES):
  prompt = f"""
Generate {count} unique NBRC TMC/CRT/RRT board-style multiple-choice respiratory care questions specifically on: {topic}.
Include a mix of ~25% foundational recall and ~75% critical thinking (application & analysis).
Vary patient presentations and numbers. Return ONLY a valid JSON array of {count} objects matching this exact structure:
[
  {{
    "topic": "{topic}",
    "question": "Clinical scenario and question",
    "options": ["Option A", "Option B", "Option C", "Option D"],
    "correctIndex": 0,
    "rationale": "Concise 1-2 sentence clinical explanation."
  }}
]
"""
  payload = {
      "contents": [{"parts": [{"text": prompt}]}],
      "generationConfig": {"responseMimeType": "application/json"},
  }

  req = urllib.request.Request(
      URL,
      data=json.dumps(payload).encode("utf-8"),
      headers={"Content-Type": "application/json"},
      method="POST",
  )

  data = None
  for attempt in range(4):
    try:
      with urllib.request.urlopen(req, timeout=240) as resp:
        data = json.loads(resp.read().decode("utf-8"))
      break
    except urllib.error.HTTPError as e:
      body = e.read().decode("utf-8", errors="replace")[:300]
      if e.code in (429, 500, 503, 504) and attempt < 3:
        wait_time = 20 * (attempt + 1)
        print(
            f"HTTP {e.code} on '{topic}' (batch {i+1}): {body}. Retrying in"
            f" {wait_time}s..."
        )
        time.sleep(wait_time)
      else:
        raise RuntimeError(f"HTTP {e.code}: {body}") from e
    except (TimeoutError, socket.timeout, urllib.error.URLError) as e:
      if attempt < 3:
        wait_time = 20 * (attempt + 1)
        print(
            f"Timeout/network error on '{topic}' (batch {i+1}): {e}. Retrying"
            f" in {wait_time}s..."
        )
        time.sleep(wait_time)
      else:
        raise

  raw_text = data["candidates"][0]["content"]["parts"][0]["text"]
  batch = json.loads(raw_text)

  for q in batch:
    q["id"] = next_id
    next_id += 1
    all_questions.append(q)

  print(f"Batch {i+1}/{len(BATCHES)} done ({len(batch)} questions on {topic})")
  if i < len(BATCHES) - 1:
    time.sleep(10)

output = {
    "date": datetime.now(timezone.utc).strftime("%Y-%m-%d"),
    "count": len(all_questions),
    "questions": all_questions,
}

with open("questions.json", "w", encoding="utf-8") as f:
  json.dump(output, f, indent=2)

print(
    f"Successfully generated {len(all_questions)} questions for"
    f" {output['date']}"
)
