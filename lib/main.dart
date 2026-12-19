import 'package:flutter/material.dart';
import 'screens/daily_quiz_screen.dart';
import 'services/notification_service.dart';
import 'widget_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await NotificationService.instance.scheduleDailyReminder(hour: 19, minute: 30);
  await WidgetService.init();
  runApp(const RespiqApp());
}

class RespiqApp extends StatelessWidget {
  const RespiqApp({super.key});

  @override
  Widget build(BuildContext context) {
    const bgColor = Color(0xFF0F1417);
    const tealAccent = Color(0xFF26A69A);

    final darkTheme = ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: tealAccent,
        brightness: Brightness.dark,
        surface: bgColor,
      ),
      useMaterial3: true,
    );

    return MaterialApp(
      title: 'RespiQ',
      debugShowCheckedModeBanner: false,
      theme: darkTheme,
      darkTheme: darkTheme,
      themeMode: ThemeMode.dark,
      home: const DailyQuizScreen(),
    );
  }
}
