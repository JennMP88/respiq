import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/nbrc_question.dart';
import '../services/question_service.dart';
import '../widget_service.dart';

class DailyQuizScreen extends StatefulWidget {
  const DailyQuizScreen({super.key});

  @override
  State<DailyQuizScreen> createState() => _DailyQuizScreenState();
}

class _DailyQuizScreenState extends State<DailyQuizScreen> {
  static const _bgColor = Color(0xFF0F1417);
  static const _cardColor = Color(0xFF1D2327);
  static const _borderColor = Color(0xFF2B3338);
  static const _tealAccent = Color(0xFF26A69A);

  static const _streakKey = 'respiq_streak_days';
  static const _bestStreakKey = 'respiq_best_streak_days';
  static const _lastActiveDateKey = 'respiq_last_active_date';

  final _service = QuestionService();
  late Future<QuestionBatch> _batchFuture;

  int _currentIndex = 0;
  int _streakDays = 0;
  int _bestStreakDays = 0;
  String? _lastActiveDate;
  bool _showSummary = false;
  final Map<int, int> _selectedAnswers = {};

  @override
  void initState() {
    super.initState();
    _loadStreak();
    _batchFuture = _service.loadDailyQuestions();
  }

  String _dateKey(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  DateTime _dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  Future<void> _loadStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateOnly(DateTime.now());
    final todayKey = _dateKey(today);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    var savedStreak = prefs.getInt(_streakKey) ?? 0;
    final savedBest = prefs.getInt(_bestStreakKey) ?? savedStreak;
    final lastDate = prefs.getString(_lastActiveDateKey);

    if (lastDate != null && lastDate != todayKey && lastDate != yesterdayKey) {
      savedStreak = 0;
      await prefs.setInt(_streakKey, 0);
    }

    if (mounted) {
      setState(() {
        _streakDays = savedStreak;
        _bestStreakDays = savedBest;
        _lastActiveDate = lastDate;
      });
    }
  }

  Future<void> _recordStudyActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateOnly(DateTime.now());
    final todayKey = _dateKey(today);
    final yesterdayKey = _dateKey(today.subtract(const Duration(days: 1)));

    if (_lastActiveDate == todayKey) {
      if (_streakDays == 0) {
        final fallbackBest = _bestStreakDays > 1 ? _bestStreakDays : 1;
        await prefs.setInt(_streakKey, 1);
        await prefs.setInt(_bestStreakKey, fallbackBest);
        await WidgetService.syncDailyCard(
          streakDays: 1,
          topic: 'Respiratory Daily',
          questionPreview: 'Tap to keep your streak alive 🔥',
        );
        if (mounted) {
          setState(() {
            _streakDays = 1;
            _bestStreakDays = fallbackBest;
          });
        }
      }
      return;
    }

    final nextStreak = (_lastActiveDate == yesterdayKey) ? _streakDays + 1 : 1;
    final nextBest = nextStreak > _bestStreakDays ? nextStreak : _bestStreakDays;

    await prefs.setInt(_streakKey, nextStreak);
    await prefs.setInt(_bestStreakKey, nextBest);
    await prefs.setString(_lastActiveDateKey, todayKey);
    await WidgetService.syncDailyCard(
      streakDays: nextStreak,
      topic: 'Respiratory Daily',
      questionPreview: 'Tap to keep your streak alive 🔥',
    );

    if (mounted) {
      setState(() {
        _streakDays = nextStreak;
        _bestStreakDays = nextBest;
        _lastActiveDate = todayKey;
      });
    }
  }

  Future<void> _onSelectAnswer(int questionIndex, int optionIndex) async {
    if (_selectedAnswers.containsKey(questionIndex)) return;
    setState(() => _selectedAnswers[questionIndex] = optionIndex);
    await _recordStudyActivity();
  }

  void _refresh() {
    setState(() {
      _currentIndex = 0;
      _showSummary = false;
      _selectedAnswers.clear();
      _batchFuture = _service.loadDailyQuestions(forceRefresh: true);
    });
  }

  String _formatShortDate(String raw) {
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[parsed.month - 1]} ${parsed.day}';
  }

  String _letterFor(int index) {
    const letters = ['A.', 'B.', 'C.', 'D.', 'E.', 'F.'];
    return index < letters.length ? letters[index] : '${index + 1}.';
  }

  int _scoreFor(QuestionBatch batch) {
    var score = 0;
    for (var i = 0; i < batch.questions.length; i++) {
      if (_selectedAnswers[i] == batch.questions[i].correctIndex) {
        score++;
      }
    }
    return score;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(),
            const Divider(height: 1, thickness: 1, color: _borderColor),
            Expanded(
              child: FutureBuilder<QuestionBatch>(
                future: _batchFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: _tealAccent),
                    );
                  }
                  if (snapshot.hasError || !snapshot.hasData) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Could not load today's questions.",
                              style: TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _refresh,
                              child: const Text('Try Again'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final batch = snapshot.data!;
                  if (batch.questions.isEmpty) {
                    return const Center(
                      child: Text(
                        'No questions in this batch.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  if (_showSummary) {
                    return _buildSummary(batch);
                  }

                  final safeIndex =
                      _currentIndex.clamp(0, batch.questions.length - 1);
                  final q = batch.questions[safeIndex];
                  final picked = _selectedAnswers[safeIndex];
                  final isLast = safeIndex == batch.questions.length - 1;
                  final dateLabel = batch.date.isNotEmpty
                      ? _formatShortDate(batch.date)
                      : '${safeIndex + 1}/${batch.questions.length}';

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'QUESTION OF THE DAY',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.55),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              dateLabel,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${q.topic} · NBRC-style practice',
                          style: const TextStyle(
                            color: _tealAccent,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          q.question,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 20),
                        for (var i = 0; i < q.options.length; i++) ...[
                          _buildOptionTile(
                            index: i,
                            text: q.options[i],
                            picked: picked,
                            correctIndex: q.correctIndex,
                            onTap: () => _onSelectAnswer(safeIndex, i),
                          ),
                          if (i < q.options.length - 1)
                            const SizedBox(height: 12),
                        ],
                        if (picked != null) ...[
                          const SizedBox(height: 18),
                          Builder(
                            builder: (context) {
                              final isCorrect = picked == q.correctIndex;
                              return Container(
                                width: double.infinity,
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: _cardColor,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isCorrect
                                        ? _tealAccent
                                        : _tealAccent.withValues(alpha: 0.45),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      height: 4,
                                      width: double.infinity,
                                      color: _tealAccent,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(16),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (isCorrect) ...[
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 8,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: _tealAccent
                                                        .withValues(alpha: 0.16),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            999),
                                                    border: Border.all(
                                                      color: _tealAccent
                                                          .withValues(alpha: 0.45),
                                                    ),
                                                  ),
                                                  child: const Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .check_circle_outline,
                                                        size: 13,
                                                        color: _tealAccent,
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        'CORRECT ANSWER',
                                                        style: TextStyle(
                                                          color: _tealAccent,
                                                          fontSize: 11,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          letterSpacing: 0.6,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                              ],
                                              Expanded(
                                                child: Text(
                                                  isCorrect
                                                      ? 'Correct'
                                                      : 'Correct answer: ${_letterFor(q.correctIndex)} ${q.options[q.correctIndex]}',
                                                  style: const TextStyle(
                                                    color: _tealAccent,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 15,
                                                    height: 1.3,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          if (q.rationale.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Text(
                                              q.rationale,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                height: 1.45,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            TextButton.icon(
                              onPressed: safeIndex == 0
                                  ? null
                                  : () => setState(
                                      () => _currentIndex = safeIndex - 1),
                              icon: const Icon(Icons.chevron_left),
                              label: const Text('Prev'),
                            ),
                            const Spacer(),
                            Text(
                              '${safeIndex + 1} / ${batch.questions.length}',
                              style: const TextStyle(color: Colors.white54),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: () => setState(() {
                                if (isLast) {
                                  _showSummary = true;
                                } else {
                                  _currentIndex = safeIndex + 1;
                                }
                              }),
                              icon: Icon(
                                isLast ? Icons.check : Icons.chevron_right,
                              ),
                              label: Text(isLast ? 'Summary' : 'Next'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          const Icon(Icons.air, color: _tealAccent, size: 24),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Respiratory Daily',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: _tealAccent,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh, size: 20, color: Colors.white54),
            tooltip: 'Reload batch',
            visualDensity: VisualDensity.compact,
          ),
          const SizedBox(width: 4),
          Tooltip(
            message: 'Best streak: $_bestStreakDays days',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.local_fire_department_outlined,
                  color: Colors.amber,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  '$_streakDays days',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionTile({
    required int index,
    required String text,
    required int? picked,
    required int correctIndex,
    required VoidCallback onTap,
  }) {
    final isSelected = picked == index;
    final isAnswered = picked != null;
    final isCorrectOption = index == correctIndex;

    Color border = _borderColor;
    Color letterColor = Colors.white54;
    if (isAnswered && isCorrectOption) {
      border = _tealAccent;
      letterColor = _tealAccent;
    } else if (isSelected) {
      border = Colors.redAccent;
      letterColor = Colors.redAccent;
    }

    return Material(
      color: _cardColor,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isAnswered ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  _letterFor(index),
                  style: TextStyle(
                    color: letterColor,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16.5,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary(QuestionBatch batch) {
    final score = _scoreFor(batch);
    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _borderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Batch Summary',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$score / ${batch.questions.length} correct',
              style: const TextStyle(
                color: _tealAccent,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Current streak: $_streakDays days (Best: $_bestStreakDays)',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: () => setState(() {
                    _showSummary = false;
                    _currentIndex = 0;
                  }),
                  child: const Text('Review'),
                ),
                const SizedBox(width: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _tealAccent),
                  onPressed: () => setState(() {
                    _selectedAnswers.clear();
                    _currentIndex = 0;
                    _showSummary = false;
                  }),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
