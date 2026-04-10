import 'package:home_widget/home_widget.dart';
import 'dart:convert';

class HomeWidgetService {
  static const String _appGroupId = 'group.com.example.calendarTodoApp';
  static const String _androidWidgetName = 'CalendarTodoWidget';

  static Future<void> initialize() async {
    await HomeWidget.setAppGroupId(_appGroupId);
  }

  static Future<void> updateWidget({
    required List<Map<String, dynamic>> events,
    required List<Map<String, dynamic>> tasks,
    required String selectedDate,
  }) async {
    final widgetData = {
      'events': jsonEncode(events),
      'tasks': jsonEncode(tasks),
      'selectedDate': selectedDate,
      'lastUpdated': DateTime.now().toIso8601String(),
    };

    for (final entry in widgetData.entries) {
      await HomeWidget.saveWidgetData(entry.key, entry.value);
    }

    await HomeWidget.updateWidget(
      androidName: _androidWidgetName,
      iOSName: 'CalendarTodoWidget',
    );
  }

  static Future<void> handleTaskToggle(String taskId) async {
    await HomeWidget.saveWidgetData<String>('taskToggle', taskId);
    await HomeWidget.updateWidget(
      androidName: _androidWidgetName,
      iOSName: 'CalendarTodoWidget',
    );
  }

  static Stream<Uri?> get widgetClicked => HomeWidget.widgetClicked;

  static Future<Map<String, dynamic>?> getData(String key) async {
    final data = await HomeWidget.getWidgetData<String>(key);
    if (data == null) return null;
    try {
      return jsonDecode(data) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }
}
