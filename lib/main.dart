import 'package:flutter/material.dart';
import 'screens/daily_quiz_screen.dart';

void main() {
  runApp(const RespiqApp());
}

class RespiqApp extends StatelessWidget {
  const RespiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RespiQ',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const DailyQuizScreen(),
    );
  }
}
