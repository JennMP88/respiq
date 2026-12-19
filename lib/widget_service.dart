import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

class WidgetService {
  WidgetService._();

  // Used on iOS later (must match the App Group ID in Xcode)
  static const _appGroupId = 'group.com.respiq.app';

  static Future<void> init() async {
    if (kIsWeb) return;
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> syncDailyCard({
    required int streakDays,
    required String topic,
    required String questionPreview,
  }) async {
    if (kIsWeb) return;
    await HomeWidget.saveWidgetData<int>('streak_days', streakDays);
    await HomeWidget.saveWidgetData<String>('topic', topic);
    await HomeWidget.saveWidgetData<String>('question_preview', questionPreview);
    await HomeWidget.updateWidget(
      androidName: 'RespiqWidgetProvider',
      iOSName: 'RespiqWidget',
    );
  }
}
