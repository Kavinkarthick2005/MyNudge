import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/reminder.dart';
import '../models/reminder_category.dart';
import '../models/reminder_priority.dart';
import '../models/reminder_repeat.dart';
import '../models/reminder_status.dart';
import 'notification_service.dart';
import 'home_widget_service.dart';

class ReminderRepository {
  static const String boxName = 'remindersBox';
  late Box<Reminder> _box;
  final NotificationService _notificationService;
  final HomeWidgetService _homeWidgetService;

  ReminderRepository(this._notificationService, this._homeWidgetService);

  Future<void> init() async {
    try {
      _box = await Hive.openBox<Reminder>(boxName);
    } catch (e) {
      // Hive corruption detected: delete corrupt box and re-open fresh.
      if (kDebugMode) {
        // ignore: avoid_print
        print('[ReminderRepository] Hive corruption — resetting: $e');
      }
      await Hive.deleteBoxFromDisk(boxName);
      _box = await Hive.openBox<Reminder>(boxName);
    }
  }

  Future<void> addReminder(Reminder reminder) async {
    try {
      await _box.put(reminder.id, reminder);
      if (reminder.status != ReminderStatus.completed &&
          reminder.status != ReminderStatus.archived) {
        await _notificationService.scheduleReminder(reminder);
      }
      await _homeWidgetService.updateWidgets(getAllReminders());
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] addReminder error: $e');
    }
  }

  Future<void> updateReminder(Reminder reminder) async {
    try {
      await _box.put(reminder.id, reminder);
      // Cancel old alarm
      await _notificationService.cancelReminder(reminder.id);

      // Reschedule if not completed or archived
      if (reminder.status != ReminderStatus.completed &&
          reminder.status != ReminderStatus.archived) {
        await _notificationService.scheduleReminder(reminder);
      }
      await _homeWidgetService.updateWidgets(getAllReminders());
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] updateReminder error: $e');
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await _box.delete(id);
      await _notificationService.cancelReminder(id);
      await _homeWidgetService.updateWidgets(getAllReminders());
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] deleteReminder error: $e');
    }
  }

  Future<void> clearAll() async {
    try {
      await _box.clear();
      await _homeWidgetService.updateWidgets([]);
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] clearAll error: $e');
    }
  }

  Reminder? getReminder(String id) {
    try {
      return _box.get(id);
    } catch (_) {
      return null;
    }
  }

  List<Reminder> getAllReminders() {
    try {
      return _box.values.toList();
    } catch (_) {
      return [];
    }
  }

  List<Reminder> searchReminders(String query) {
    if (query.isEmpty) return getAllReminders();
    final lowerQuery = query.toLowerCase();
    try {
      return _box.values.where((r) {
        return r.title.toLowerCase().contains(lowerQuery) ||
            (r.description?.toLowerCase().contains(lowerQuery) ?? false) ||
            r.tags.any((tag) => tag.toLowerCase().contains(lowerQuery)) ||
            (r.notes?.toLowerCase().contains(lowerQuery) ?? false);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> archiveReminder(String id) async {
    final reminder = getReminder(id);
    if (reminder != null) {
      await updateReminder(reminder.copyWith(
        isArchived: true,
        status: ReminderStatus.archived,
        updatedAt: DateTime.now(),
      ));
    }
  }

  Future<void> restoreReminder(String id) async {
    final reminder = getReminder(id);
    if (reminder != null) {
      await updateReminder(reminder.copyWith(
        isArchived: false,
        status: reminder.completedAt != null
            ? ReminderStatus.completed
            : ReminderStatus.pending,
        updatedAt: DateTime.now(),
      ));
    }
  }

  Future<void> deleteAll() async {
    try {
      final keys = _box.keys;
      for (var key in keys) {
        await _notificationService.cancelReminder(key.toString());
      }
      await _box.clear();
      await _homeWidgetService.updateWidgets(getAllReminders());
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] deleteAll error: $e');
    }
  }

  Future<void> deleteCompleted() async {
    try {
      final completedReminders = _box.values
          .where((r) => r.status == ReminderStatus.completed)
          .toList();

      for (var r in completedReminders) {
        await _notificationService.cancelReminder(r.id);
      }

      final keys = completedReminders.map((r) => r.id).toList();
      await _box.deleteAll(keys);
      await _homeWidgetService.updateWidgets(getAllReminders());
    } catch (e) {
      if (kDebugMode) print('[ReminderRepository] deleteCompleted error: $e');
    }
  }

  Future<void> toggleCompleted(String id) async {
    final reminder = getReminder(id);
    if (reminder != null) {
      final isNowCompleted = reminder.status != ReminderStatus.completed;

      await updateReminder(reminder.copyWith(
        status:
            isNowCompleted ? ReminderStatus.completed : ReminderStatus.pending,
        completedAt: isNowCompleted ? DateTime.now() : null,
        updatedAt: DateTime.now(),
      ));
    }
  }

  Future<void> togglePinned(String id) async {
    final reminder = getReminder(id);
    if (reminder != null) {
      await updateReminder(reminder.copyWith(
        isPinned: !reminder.isPinned,
        updatedAt: DateTime.now(),
      ));
    }
  }

  Future<void> clearCompleted() async {
    await deleteCompleted();
  }

  List<Reminder> getPinned() {
    try {
      return _box.values.where((r) => r.isPinned && !r.isArchived).toList();
    } catch (_) {
      return [];
    }
  }

  List<Reminder> getToday() {
    final now = DateTime.now();
    try {
      return _box.values.where((r) {
        if (r.isArchived) return false;
        if (r.date == null) return false;
        return r.date!.year == now.year &&
            r.date!.month == now.month &&
            r.date!.day == now.day;
      }).toList();
    } catch (_) {
      return [];
    }
  }

  List<Reminder> getUpcoming() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    try {
      return _box.values.where((r) {
        if (r.isArchived) return false;
        if (r.date == null) return false;
        return r.date!.isAfter(today);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  List<Reminder> getOverdue() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    try {
      return _box.values.where((r) {
        if (r.isArchived || r.status == ReminderStatus.completed) return false;
        if (r.date == null) return false;
        return r.date!.isBefore(today);
      }).toList();
    } catch (_) {
      return [];
    }
  }

  String exportReminders() {
    try {
      final all = getAllReminders();
      final jsonList = all.map((r) => r.toJson()).toList();
      return jsonEncode(jsonList);
    } catch (_) {
      return '[]';
    }
  }

  Future<int> importReminders(String jsonString) async {
    int importedCount = 0;
    try {
      final List<dynamic> jsonList = jsonDecode(jsonString);
      for (var json in jsonList) {
        final reminder = Reminder.fromJson(json as Map<String, dynamic>);
        // Prevent duplicate UUIDs by skipping existing items
        if (_box.containsKey(reminder.id)) {
          continue;
        }
        await _box.put(reminder.id, reminder);
        if (reminder.status != ReminderStatus.completed &&
            reminder.status != ReminderStatus.archived) {
          await _notificationService.scheduleReminder(reminder);
        }
        importedCount++;
      }
      await _homeWidgetService.updateWidgets(getAllReminders());
      return importedCount;
    } catch (e) {
      throw const FormatException('Invalid or malformed JSON data');
    }
  }

  // ── Debug-only: seed sample data ──────────────────────────────────────────
  /// Seeds 5 sample nudges. Only runs when the DB is empty.
  /// Call site must be guarded with `if (kDebugMode)` in main.dart.
  Future<void> seedSampleData() async {
    if (_box.isNotEmpty) return;

    final now = DateTime.now();
    final samples = [
      Reminder(
        id: 'sample-commit',
        title: 'Push GitHub Commit',
        description: 'Keep the streak going',
        date: now,
        hour: 21,
        minute: 0,
        category: ReminderCategory.work,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.daily,
        status: ReminderStatus.pending,
        notificationEnabled: true,
        tags: const ['dev', 'github'],
        createdAt: now,
        updatedAt: now,
      ),
      Reminder(
        id: 'sample-gym',
        title: 'Gym Session',
        description: 'Leg day — no excuses',
        date: now,
        hour: 7,
        minute: 0,
        category: ReminderCategory.health,
        priority: ReminderPriority.high,
        repeat: ReminderRepeat.daily,
        status: ReminderStatus.pending,
        notificationEnabled: true,
        tags: const ['fitness'],
        createdAt: now,
        updatedAt: now,
      ),
      Reminder(
        id: 'sample-study',
        title: 'Study — 30 min',
        description: 'Flutter internals chapter',
        date: now.add(const Duration(days: 1)),
        hour: 19,
        minute: 0,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.daily,
        status: ReminderStatus.pending,
        notificationEnabled: true,
        createdAt: now,
        updatedAt: now,
      ),
      Reminder(
        id: 'sample-water',
        title: 'Drink Water',
        description: '8 glasses a day',
        date: now,
        hour: 10,
        minute: 0,
        category: ReminderCategory.health,
        priority: ReminderPriority.low,
        repeat: ReminderRepeat.daily,
        status: ReminderStatus.pending,
        notificationEnabled: true,
        createdAt: now,
        updatedAt: now,
      ),
      Reminder(
        id: 'sample-groceries',
        title: 'Buy Groceries',
        description: 'Eggs, milk, bread, fruits',
        date: now.add(const Duration(days: 2)),
        hour: 18,
        minute: 0,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        notificationEnabled: true,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    for (final r in samples) {
      await addReminder(r);
    }
  }
}
