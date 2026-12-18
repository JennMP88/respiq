import 'package:home_widget/home_widget.dart';

class WidgetService {
  static const String appGroupId = 'group.com.jpdev.respiq';
  static const String iOSWidgetName = 'RespiqHomeWidget';
  static const String androidWidgetName = 'RespiqHomeWidget';

  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(appGroupId);
  }

  static Future<void> pushScenario({
    required String prompt,
    required String category,
  }) async {
    await HomeWidget.saveWidgetData<String>('prompt', prompt);
    await HomeWidget.saveWidgetData<String>('category', category);
    await HomeWidget.updateWidget(
      iOSName: iOSWidgetName,
      androidName: androidWidgetName,
    );
  }
}
