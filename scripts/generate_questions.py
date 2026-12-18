from datetime import datetime, timezone
import json
import os
import time
import urllib.error
import urllib.request

API_KEY = os.environ["GEMINI_API_KEY"]
MODEL = "gemini-4-hydrogen"
URL = f"https://generativelanguage.googleapis.com/v1beta/models/{MODEL}:generateContent?key={API_KEY}"

TOPICS = [
    "Oxygen Therapy & Medical Gases",
    "ABG Interpretation & Clinical Assessment",
    "Mechanical Ventilation",
    "Airway Management, Equipment & Pharmacology",
]

all_questions = []
next_id = 1

for i, topic in enumerate(TOPICS):
  prompt = f"""
Generate 10 unique NBRC TMC/CRT/RRT board-style multiple-choice respiratory care questions specifically on: {topic}.
Include a mix of ~25% foundational recall and ~75% critical thinking (application & analysis).
Vary patient presentations and numbers. Return ONLY a valid JSON array of 10 objects matching this exact structure:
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

  # Retry up to 3 times if Google returns a temporary 503 (busy) or 429 (rate limit)
  for attempt in range(3):
    try:
      with urllib.request.urlopen(req, timeout=120) as resp:
        data = json.loads(resp.read().decode("utf-8"))
      break
    except urllib.error.HTTPError as e:
      if e.code in (429, 500, 503, 504) and attempt < 2:
        wait_time = 20 * (attempt + 1)
        print(
            f"Temporary {e.code} error on '{topic}'. Retrying in"
            f" {wait_time}s..."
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

  if i < len(TOPICS) - 1:
    time.sleep(15)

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
