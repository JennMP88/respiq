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
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const ScenarioHomePage(),
    );
  }
}

class ScenarioHomePage extends StatefulWidget {
  const ScenarioHomePage({super.key});

  @override
  State<ScenarioHomePage> createState() => _ScenarioHomePageState();
}

class _ScenarioHomePageState extends State<ScenarioHomePage> {
  final List<(String, String)> _scenarios = const [
    ('Oxygen Delivery', 'COPD patient on 2 L/min NC: SpO2 is 91%. Next step?'),
    ('Airway Clearance', 'Cystic fibrosis teen: compare PEP vs. HFCWO timing.'),
    ('ABG Check', 'pH 7.31, PaCO2 58, HCO3 26. Primary disorder?'),
  ];

  int _index = 0;
  String _status = 'Ready';

  Future<void> _syncWidget() async {
    final (category, prompt) = _scenarios[_index];
    try {
      await WidgetService.pushScenario(category: category, prompt: prompt);
      setState(() => _status = 'Queued widget update for "$category"');
    } catch (e) {
      setState(() => _status = 'Preview mode (no native widget channel): $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (category, prompt) = _scenarios[_index];
    return Scaffold(
      appBar: AppBar(title: const Text('RespIQ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(category, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(prompt, style: Theme.of(context).textTheme.titleMedium),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                setState(() => _index = (_index + 1) % _scenarios.length);
                _syncWidget();
              },
              child: const Text('Next Scenario & Sync Widget'),
            ),
            const SizedBox(height: 12),
            Text(_status, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
