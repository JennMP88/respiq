import 'package:flutter/material.dart';
import '../models/nbrc_question.dart';
import '../services/question_service.dart';

class DailyQuizScreen extends StatefulWidget {
  const DailyQuizScreen({super.key});

  @override
  State<DailyQuizScreen> createState() => _DailyQuizScreenState();
}

class _DailyQuizScreenState extends State<DailyQuizScreen> {
  final _service = QuestionService();
  late Future<QuestionBatch> _batchFuture;
  final Map<int, int> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _batchFuture = _service.loadDailyQuestions();
  }

  void _refresh() {
    setState(() {
      _selectedAnswers.clear();
      _batchFuture = _service.loadDailyQuestions(forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('RespiQ Daily NBRC'),
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload questions',
          ),
        ],
      ),
      body: FutureBuilder<QuestionBatch>(
        future: _batchFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load today\'s questions.'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _refresh,
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final batch = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: batch.questions.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Batch: ${batch.date} • ${batch.questions.length} questions',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                );
              }

              final qIndex = index - 1;
              final q = batch.questions[qIndex];
              final picked = _selectedAnswers[qIndex];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(q.topic,
                          style: Theme.of(context).textTheme.labelLarge),
                      const SizedBox(height: 6),
                      Text('${qIndex + 1}. ${q.question}'),
                      const SizedBox(height: 12),
                      for (var i = 0; i < q.options.length; i++)
                        RadioListTile<int>(
                          value: i,
                          groupValue: picked,
                          title: Text(q.options[i]),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedAnswers[qIndex] = val);
                            }
                          },
                        ),
                      if (picked != null) ...[
                        const Divider(),
                        Text(
                          picked == q.correctIndex
                              ? 'Correct!'
                              : 'Answer: ${q.options[q.correctIndex]}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: picked == q.correctIndex
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(q.rationale),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
