import 'dart:convert';

class NbrcQuestion {
  final String topic;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String rationale;

  const NbrcQuestion({
    required this.topic,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.rationale,
  });

  factory NbrcQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = (json['options'] as List<dynamic>? ?? const [])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final rawCorrect =
        json['correctIndex'] ??
        json['correct_index'] ??
        json['answerIndex'] ??
        0;
    final parsedIndex = rawCorrect is int
        ? rawCorrect
        : int.tryParse(rawCorrect.toString()) ?? 0;

    final safeIndex = rawOptions.isEmpty
        ? 0
        : parsedIndex.clamp(0, rawOptions.length - 1);

    final rationale =
        (json['rationale'] ?? json['explanation'] ?? '').toString();

    return NbrcQuestion(
      topic: (json['topic'] ?? json['category'] ?? 'General NBRC').toString(),
      question: (json['question'] ?? json['prompt'] ?? '').toString(),
      options: rawOptions,
      correctIndex: safeIndex,
      rationale: rationale,
    );
  }
}

class QuestionBatch {
  final String date;
  final int count;
  final List<NbrcQuestion> questions;

  const QuestionBatch({
    required this.date,
    required this.count,
    required this.questions,
  });

  static String _stripMarkdownFences(String source) {
    var text = source.trim();
    if (text.startsWith('```json')) {
      text = text.substring(7).trimLeft();
    } else if (text.startsWith('```')) {
      text = text.substring(3).trimLeft();
    }
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3).trimRight();
    }
    return text;
  }

  factory QuestionBatch.fromRawJson(String source) {
    final decoded = jsonDecode(_stripMarkdownFences(source));

    if (decoded is List) {
      final items = <NbrcQuestion>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          items.add(NbrcQuestion.fromJson(entry));
        }
      }
      return QuestionBatch(date: '', count: items.length, questions: items);
    }

    if (decoded is Map<String, dynamic>) {
      final rawList =
          decoded['questions'] ??
          decoded['items'] ??
          decoded['data'] ??
          const [];
      final items = <NbrcQuestion>[];
      if (rawList is List) {
        for (final entry in rawList) {
          if (entry is Map<String, dynamic>) {
            items.add(NbrcQuestion.fromJson(entry));
          }
        }
      }

      return QuestionBatch(
        date: (decoded['date'] ?? '').toString(),
        count: (decoded['count'] as num?)?.toInt() ?? items.length,
        questions: items,
      );
    }

    throw const FormatException('Unexpected JSON root structure');
  }
}
