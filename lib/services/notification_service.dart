import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:hive/hive.dart';
import '../models/reminder.dart';
import '../models/reminder_priority.dart';
import '../models/reminder_repeat.dart';
import '../models/notification_event.dart';
import 'package:flutter/foundation.dart';
import 'local_telemetry.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/routes/app_router.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
  
  bool _initialized = false;
  
  static const String channelGroupId = 'nudge_group';
  static const String channelGroupName = 'Nudge Group';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;

    tz.initializeTimeZones();
    // Assuming local timezone is automatically set correctly by flutter on recent versions, 
    // or we can just use tz.local safely if we don't need a specific native plugin for it.
    try {
      // Best effort local timezone configuration if needed
      // final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      // tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (e) {
      // Fallback
    }

    const AndroidInitializationSettings initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundTap,
    );

    _initialized = true;
  }
  
  @pragma('vm:entry-point')
  static void _onBackgroundTap(NotificationResponse response) {
    // For V1, the app launches or brings to foreground to handle it.
  }

  void _onNotificationTap(NotificationResponse response) {
    if (response.payload != null && response.payload!.startsWith('voice_alarm_')) {
      final id = response.payload!.replaceAll('voice_alarm_', '');
      appRouter.push('/voice_alarm/$id');
    }
  }

  Future<bool> requestPermissions() async {
    if (kIsWeb) return false;
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      
      // Request exact alarm permission for Android 12+
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
      
      return status.isGranted;
    }
    return false;
  }

  Future<void> scheduleReminder(Reminder reminder) async {
    if (kIsWeb || !reminder.notificationEnabled) return;

    final prefs = await SharedPreferences.getInstance();
    final globalNotifications = prefs.getBool('globalNotifications') ?? true;
    if (!globalNotifications) return;

    final globalVibration = prefs.getBool('vibration') ?? true;

    // Generate deterministic ID
    final int notificationId = reminder.id.hashCode;

    // Determine Importance & Priority based on Reminder Priority
    Importance importance = Importance.defaultImportance;
    Priority priority = Priority.defaultPriority;
    String channelId = 'general_channel';
    String channelName = 'General';
    bool enableVibration = reminder.vibrate && globalVibration;

    if (reminder.priority == ReminderPriority.high) {
      importance = Importance.high;
      priority = Priority.high;
      channelId = 'important_channel';
      channelName = 'Important';
    } else if (reminder.priority == ReminderPriority.critical) {
      importance = Importance.max;
      priority = Priority.max;
      channelId = 'critical_channel';
      channelName = 'Critical';
    }

    // Exact alarm fallback logic
    bool exactAlarmsEnabled = true;
    if (Platform.isAndroid) {
      exactAlarmsEnabled = await Permission.scheduleExactAlarm.isGranted;
    }

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: 'Notifications for $channelName nudges',
      importance: importance,
      priority: priority,
      groupKey: channelGroupId,
      enableVibration: enableVibration,
      ongoing: reminder.priority == ReminderPriority.critical, // Persistent for critical
      fullScreenIntent: reminder.voiceAnnouncement,
      category: reminder.voiceAnnouncement ? AndroidNotificationCategory.alarm : null,
      actions: <AndroidNotificationAction>[
        const AndroidNotificationAction(
          'mark_complete',
          'Complete',
          showsUserInterface: true,
        ),
        const AndroidNotificationAction(
          'snooze_10',
          'Snooze 10m',
          showsUserInterface: true,
        ),
      ],
    );

    final NotificationDetails notificationDetails = NotificationDetails(android: androidDetails);
    
    final payload = reminder.voiceAnnouncement ? 'voice_alarm_${reminder.id}' : reminder.id;

    // Calculate next fire time
    if (reminder.date == null || reminder.hour == null || reminder.minute == null) {
      return; // Can't schedule without time
    }

    tz.TZDateTime scheduledDate = _nextInstanceOfTime(
      reminder.date!,
      reminder.hour!,
      reminder.minute!,
      reminder.repeat,
    );

    // Don't schedule in the past
    if (scheduledDate.isBefore(tz.TZDateTime.now(tz.local))) {
      return;
    }

    final repeatInterval = _getDateTimeComponents(reminder.repeat);

    try {
      if (exactAlarmsEnabled) {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id: notificationId,
          title: reminder.title,
          body: reminder.description,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: repeatInterval,
          payload: payload,
        );
      } else {
        await _flutterLocalNotificationsPlugin.zonedSchedule(
          id: notificationId,
          title: reminder.title,
          body: reminder.description,
          scheduledDate: scheduledDate,
          notificationDetails: notificationDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: payload,
        );
      }
      
      _logAnalytics(reminder, 'Scheduled');
      await LocalTelemetry.increment(TelemetryKey.notificationsScheduled);
      
    } catch (e) {
      // Fallback caught
      // Fallback caught
    }
  }

  Future<void> cancelReminder(String reminderId) async {
    if (kIsWeb) return;
    await _flutterLocalNotificationsPlugin.cancel(id: reminderId.hashCode);
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await _flutterLocalNotificationsPlugin.cancelAll();
  }
  
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    if (kIsWeb) return [];
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  tz.TZDateTime _nextInstanceOfTime(DateTime date, int hour, int minute, ReminderRepeat repeat) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, date.year, date.month, date.day, hour, minute);

    if (scheduledDate.isBefore(now)) {
      if (repeat == ReminderRepeat.daily) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      } else if (repeat == ReminderRepeat.weekly) {
        scheduledDate = scheduledDate.add(const Duration(days: 7));
      } else if (repeat == ReminderRepeat.monthly) {
        scheduledDate = tz.TZDateTime(tz.local, scheduledDate.year, scheduledDate.month + 1, scheduledDate.day, hour, minute);
      }
    }
    return scheduledDate;
  }

  DateTimeComponents? _getDateTimeComponents(ReminderRepeat repeat) {
    switch (repeat) {
      case ReminderRepeat.daily:
        return DateTimeComponents.time;
      case ReminderRepeat.weekly:
        return DateTimeComponents.dayOfWeekAndTime;
      case ReminderRepeat.monthly:
        return DateTimeComponents.dayOfMonthAndTime;
      case ReminderRepeat.yearly:
        return DateTimeComponents.dateAndTime;
      default:
        return null;
    }
  }

  void _logAnalytics(Reminder reminder, String action) async {
    try {
      final box = Hive.box<NotificationEvent>('notification_events');
      final event = NotificationEvent(
        id: reminder.id,
        title: reminder.title,
        triggeredAt: DateTime.now(),
        action: action,
      );
      await box.add(event);
    } catch (e) {
      // Ignore if box not opened
    }
  }
}
