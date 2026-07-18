import 'dart:convert';
import 'package:home_widget/home_widget.dart';
import '../models/reminder.dart';

import 'package:flutter/foundation.dart';
import 'local_telemetry.dart';

class HomeWidgetService {
  static const String androidWidgetName = 'MyNudgeWidgetProvider';
  static const String remindersDataKey = 'all_reminders_json';
  static const String todayProgressKey = 'today_progress';
  static const String todayCompletedKey = 'today_completed';
  static const String todayTotalKey = 'today_total';
  
  static int _lastHash = 0;

  Future<void> init() async {
    if (kIsWeb) return;
    await HomeWidget.setAppGroupId('group.mynudge'); // Required for iOS, ignored on Android
  }

  Future<void> updateWidgets(List<Reminder> allReminders) async {
    if (kIsWeb) return;
    // 1. Calculate smart refresh hash
    // We only care about pending and completed reminders (not archived)
    final activeReminders = allReminders.where((r) => !r.isArchived).toList();
    
    // Sort by date/time
    activeReminders.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return 1;
      if (b.date == null) return -1;
      
      int dateCompare = a.date!.compareTo(b.date!);
      if (dateCompare != 0) return dateCompare;
      
      if (a.hour == null && b.hour == null) return 0;
      if (a.hour == null) return 1;
      if (b.hour == null) return -1;
      
      int hourCompare = a.hour!.compareTo(b.hour!);
      if (hourCompare != 0) return hourCompare;
      
      if (a.minute == null && b.minute == null) return 0;
      if (a.minute == null) return 1;
      if (b.minute == null) return -1;
      
      return a.minute!.compareTo(b.minute!);
    });

    final currentHash = Object.hashAll(
      activeReminders.map((r) => Object.hash(
        r.id, 
        r.title, 
        r.status, 
        r.date, 
        r.hour, 
        r.minute, 
        r.category, 
        r.color
      ))
    );

    if (currentHash == _lastHash) {
      return; // No meaningful changes, skip widget update
    }
    
    _lastHash = currentHash;

    // 2. Serialize all reminders to JSON
    // The native side will parse this and apply per-widget filters
    final List<Map<String, dynamic>> jsonList = activeReminders.map((r) => r.toJson()).toList();
    final jsonString = jsonEncode(jsonList);

    // 3. Calculate today's progress for quick access
    int todayCompleted = 0;
    int todayTotal = 0;
    
    final now = DateTime.now();
    for (var r in activeReminders) {
      if (r.date != null && 
          r.date!.year == now.year && 
          r.date!.month == now.month && 
          r.date!.day == now.day) {
        todayTotal++;
        if (r.status.name == 'completed') {
          todayCompleted++;
        }
      }
    }
    
    double todayProgress = todayTotal > 0 ? (todayCompleted / todayTotal) : 0.0;

    // 4. Save data to SharedPreferences (for Native access)
    await HomeWidget.saveWidgetData<String>(remindersDataKey, jsonString);
    await HomeWidget.saveWidgetData<double>(todayProgressKey, todayProgress);
    await HomeWidget.saveWidgetData<int>(todayCompletedKey, todayCompleted);
    await HomeWidget.saveWidgetData<int>(todayTotalKey, todayTotal);

    // 5. Trigger Native Widget Update
    await HomeWidget.updateWidget(
      name: androidWidgetName,
      androidName: androidWidgetName, // Exact name of the Kotlin class
    );
    await LocalTelemetry.increment(TelemetryKey.widgetsUpdated);
  }
}
