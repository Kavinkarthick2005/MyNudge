import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../services/notification_service.dart';
import '../../../models/reminder.dart';
import '../../../models/reminder_category.dart';
import '../../../models/reminder_priority.dart';
import '../../../models/reminder_repeat.dart';
import '../../../models/reminder_status.dart';

import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../reminder/providers/reminder_provider.dart';
import '../../../services/local_telemetry.dart';

class NotificationDebugScreen extends ConsumerStatefulWidget {
  const NotificationDebugScreen({super.key});

  @override
  ConsumerState<NotificationDebugScreen> createState() => _NotificationDebugScreenState();
}

class _NotificationDebugScreenState extends ConsumerState<NotificationDebugScreen> {
  final NotificationService _notificationService = NotificationService();
  String _permissionStatus = 'Checking...';
  List<PendingNotificationRequest> _pendingNotifications = [];

  @override
  void initState() {
    super.initState();
    _checkPermissions();
    _refreshPending();
  }

  Future<void> _checkPermissions() async {
    final notification = await Permission.notification.status;
    final exactAlarm = await Permission.scheduleExactAlarm.status;
    
    setState(() {
      _permissionStatus = 'Notification: ${notification.name}\\nExact Alarm: ${exactAlarm.name}';
    });
  }

  Future<void> _refreshPending() async {
    final pending = await _notificationService.getPendingNotifications();
    setState(() {
      _pendingNotifications = pending;
    });
  }

  Future<void> _requestPermissions() async {
    await _notificationService.requestPermissions();
    await _checkPermissions();
  }

  Future<void> _testImmediate() async {
    final reminder = Reminder(
      id: 'test_immediate',
      title: 'Immediate Test Notification',
      description: 'This is a test notification fired immediately.',
      date: DateTime.now(),
      hour: DateTime.now().hour,
      minute: DateTime.now().minute,
      category: ReminderCategory.personal,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      notificationEnabled: true,
      vibrate: true,
      isPinned: false,
    );
    // Directly schedule slightly in the future to simulate immediate
    final plugin = FlutterLocalNotificationsPlugin();
    await plugin.show(
      id: 0,
      title: reminder.title,
      body: reminder.description,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test Channel',
          importance: Importance.max,
          priority: Priority.max,
        ),
      ),
    );
  }

  Future<void> _testSchedule30s() async {
    final now = DateTime.now().add(const Duration(seconds: 30));
    final reminder = Reminder(
      id: 'test_30s',
      title: 'Scheduled Test',
      description: 'Scheduled exactly 30 seconds ago.',
      date: now,
      hour: now.hour,
      minute: now.minute,
      category: ReminderCategory.personal,
      priority: ReminderPriority.critical,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      notificationEnabled: true,
      vibrate: true,
      isPinned: false,
    );
    await _notificationService.scheduleReminder(reminder);
    await _refreshPending();
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scheduled for 30s from now!')),
      );
    }
  }

  Future<void> _cancelAll() async {
    await _notificationService.cancelAll();
    await _refreshPending();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Developer Options'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildTelemetryCard(),
          const SizedBox(height: 16),
          _buildCard(
            'Permissions',
            Text(_permissionStatus, style: const TextStyle(fontWeight: FontWeight.bold)),
            action: FilledButton(
              onPressed: _requestPermissions,
              style: FilledButton.styleFrom(backgroundColor: Colors.orange),
              child: const Text('Request'),
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            'Actions',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: _testImmediate,
                  icon: const Icon(Icons.flash_on),
                  label: const Text('Fire Immediate Notification'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _testSchedule30s,
                  icon: const Icon(Icons.timer),
                  label: const Text('Schedule in 30 Seconds'),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _cancelAll,
                  icon: const Icon(Icons.delete_sweep),
                  label: const Text('Cancel All Notifications'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildCard(
            'Pending Scheduled Alarms',
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total: ${_pendingNotifications.length}'),
                    TextButton(
                      onPressed: _refreshPending,
                      child: const Text('Refresh'),
                    ),
                  ],
                ),
                if (_pendingNotifications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No pending notifications.', textAlign: TextAlign.center),
                  )
                else
                  ..._pendingNotifications.map((p) => ListTile(
                        title: Text(p.title ?? 'No title'),
                        subtitle: Text(p.body ?? 'No body'),
                        trailing: Text('ID: ${p.id}'),
                        dense: true,
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(String title, Widget child, {Widget? action}) {
    return Card(
      elevation: 0,
      color: Colors.orange.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.orange.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.orange.shade800,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                if (action != null) action,
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryCard() {
    return _buildCard(
      'Local Telemetry (Debug)',
      FutureBuilder<Map<String, dynamic>>(
        future: () async {
          final repo = ref.read(reminderRepositoryProvider);
          final reminders = repo.getAllReminders();
          final jsonStr = repo.exportReminders();
          final bytes = utf8.encode(jsonStr).length;
          return LocalTelemetry.snapshot(
            reminderCount: reminders.length,
            dbSizeBytes: bytes,
          );
        }(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final data = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: data.entries.map((e) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                    Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
