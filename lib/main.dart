import 'package:flutter/material.dart';
import 'widget_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await WidgetService.initialize();
  } catch (_) {
    // Web/desktop preview does not have native App Groups.
  }
  runApp(const RespiqApp());
}

class RespiqApp extends StatelessWidget {
  const RespiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RespIQ',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        scaffoldBackgroundColor: const Color(0xFF0E1415),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4DD0B1),
          brightness: Brightness.dark,
        ),
      ),
      home: const ScenarioHomePage(),
    );
  }
}

class DailyQuestion {
  final String date;
  final String category;
  final String subtitle;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String rationale;

  const DailyQuestion({
    required this.date,
    required this.category,
    required this.subtitle,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.rationale,
  });
}

class ScenarioHomePage extends StatefulWidget {
  const ScenarioHomePage({super.key});

  @override
  State<ScenarioHomePage> createState() => _ScenarioHomePageState();
}

class _ScenarioHomePageState extends State<ScenarioHomePage> {
  final List<DailyQuestion> _questions = const [
    DailyQuestion(
      date: 'Dec 18',
      category: 'Oxygen therapy',
      subtitle: 'NBRC-style practice',
      prompt:
          'A patient receiving oxygen through a simple face mask at 3 L/min is at greatest risk for which complication?',
      options: [
        'Oxygen toxicity',
        'CO₂ rebreathing',
        'Absorption atelectasis',
        'Pulmonary barotrauma',
      ],
      correctIndex: 1,
      rationale:
          'A simple face mask requires at least 5 L/min to flush exhaled CO₂ from the mask reservoir. Below 5 L/min, CO₂ rebreathing can occur.',
    ),
    DailyQuestion(
      date: 'Dec 19',
      category: 'Airway clearance',
      subtitle: 'NBRC-style practice',
      prompt:
          'Which device provides positive expiratory pressure (PEP) with oscillation to mobilize secretions?',
      options: [
        'Simple face mask',
        'Aerobika',
        'Venturi mask',
        'Pulse oximeter',
      ],
      correctIndex: 1,
      rationale:
          'Aerobika is an oscillating PEP (OPEP) device that combines positive pressure with airway vibrations to loosen mucus.',
    ),
  ];

  int _index = 0;
  int? _selectedIndex;
  int _todayCorrect = 0;
  int _streakDays = 1;
  String? _lastCheckInDate;

  String get _todayKey => DateTime.now().toIso8601String().substring(0, 10);

  @override
  void initState() {
    super.initState();
    _checkInForToday();
  }

  void _checkInForToday() {
    final today = _todayKey;
    if (_lastCheckInDate != today) {
      if (_lastCheckInDate != null) {
        _streakDays += 1;
      }
      _todayCorrect = 0;
      _lastCheckInDate = today;
    }
  }

  Future<void> _syncWidget() async {
    final q = _questions[_index];
    try {
      await WidgetService.pushScenario(
        category: '${q.category} · ${q.date}',
        prompt: q.prompt,
      );
    } catch (_) {
      // Expected in Chrome preview mode.
    }
  }

  void _selectOption(int optionIndex) {
    if (_selectedIndex != null) return;
    _checkInForToday();
    final isCorrect = optionIndex == _questions[_index].correctIndex;

    setState(() {
      _selectedIndex = optionIndex;
      if (isCorrect) {
        _todayCorrect += 1;
      }
    });
    _syncWidget();
  }

  void _nextQuestion() {
    setState(() {
      _index = (_index + 1) % _questions.length;
      _selectedIndex = null;
    });
    _syncWidget();
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_index];
    const labels = ['A.', 'B.', 'C.', 'D.'];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.air, color: Color(0xFF4DD0B1), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Respiratory Daily',
                            style: TextStyle(
                              color: Color(0xFF4DD0B1),
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            color: Color(0xFF4DD0B1),
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_todayCorrect today',
                            style: const TextStyle(
                              color: Color(0xFFE6ECEC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.local_fire_department,
                            color: Color(0xFFF5A65B),
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _streakDays == 1 ? '1 day' : '$_streakDays days',
                            style: const TextStyle(
                              color: Color(0xFFE6ECEC),
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Color(0xFF222D2F), height: 1),
                  const SizedBox(height: 18),

                  // Eyebrow + Date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'QUESTION OF THE DAY',
                        style: TextStyle(
                          color: Color(0xFF9FB0B2),
                          fontSize: 12,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        q.date,
                        style: const TextStyle(
                          color: Color(0xFFC4D0D2),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Category subtitle
                  Text(
                    '${q.category} · ${q.subtitle}',
                    style: const TextStyle(
                      color: Color(0xFF4DD0B1),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Question prompt
                  Text(
                    q.prompt,
                    style: const TextStyle(
                      color: Color(0xFFF3F6F6),
                      fontSize: 19,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 22),

                  // Answer options
                  ...List.generate(q.options.length, (i) {
                    final isSelected = _selectedIndex == i;
                    final isCorrect = i == q.correctIndex;
                    final showFeedback = _selectedIndex != null;

                    Color bgColor = const Color(0xFF1B2325);
                    Color borderColor = const Color(0xFF2C383B);
                    if (showFeedback && isCorrect) {
                      bgColor = const Color(0xFF16352F);
                      borderColor = const Color(0xFF4DD0B1);
                    } else if (showFeedback && isSelected && !isCorrect) {
                      bgColor = const Color(0xFF3A1F21);
                      borderColor = const Color(0xFFE57373);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _selectOption(i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor, width: 1.2),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 26,
                                child: Text(
                                  labels[i],
                                  style: const TextStyle(
                                    color: Color(0xFF9FB0B2),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  q.options[i],
                                  style: const TextStyle(
                                    color: Color(0xFFEAF0F0),
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // Rationale + Next button after answering
                  if (_selectedIndex != null) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151E20),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF283538)),
                      ),
                      child: Text(
                        q.rationale,
                        style: const TextStyle(
                          color: Color(0xFFD0DBDC),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _nextQuestion,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF4DD0B1),
                        foregroundColor: const Color(0xFF0E1415),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Next Question',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
