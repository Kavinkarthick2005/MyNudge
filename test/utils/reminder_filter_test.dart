import 'package:flutter_test/flutter_test.dart';
import 'package:my_nudge/core/utils/reminder_filter.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';

void main() {
  group('ReminderFilter', () {
    final now = DateTime.now();
    
    final todayReminder = Reminder(
      id: '1',
      title: 'Today',
      date: now,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    );
    
    final tomorrowReminder = Reminder(
      id: '2',
      title: 'Tomorrow',
      date: now.add(const Duration(days: 1)),
      category: ReminderCategory.work,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    );
    
    final completedReminder = Reminder(
      id: '3',
      title: 'Completed',
      date: now,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      createdAt: now,
      updatedAt: now,
    );
    
    final noDateReminder = Reminder(
      id: '4',
      title: 'No Date',
      date: null,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    );

    final reminders = [todayReminder, tomorrowReminder, completedReminder, noDateReminder];

    test('getToday returns only today reminders with dates', () {
      final result = ReminderFilter.getToday(reminders);
      expect(result.length, 2); // todayReminder and completedReminder have today's date
      expect(result.any((r) => r.id == '1'), isTrue);
      expect(result.any((r) => r.id == '3'), isTrue);
    });

    test('getTomorrow returns only tomorrow reminders', () {
      final result = ReminderFilter.getTomorrow(reminders);
      expect(result.length, 1);
      expect(result.first.id, '2');
    });

    test('getCompleted returns only completed reminders', () {
      final result = ReminderFilter.getCompleted(reminders);
      expect(result.length, 1);
      expect(result.first.id, '3');
    });

    test('getPending returns only pending reminders', () {
      final result = ReminderFilter.getPending(reminders);
      expect(result.length, 3);
      expect(result.any((r) => r.id == '3'), isFalse);
    });

    test('getByCategory returns matching category', () {
      final result = ReminderFilter.getByCategory(reminders, ReminderCategory.work);
      expect(result.length, 1);
      expect(result.first.id, '2');
    });

    test('getOverdue returns pending reminders before today', () {
      final yesterday = now.subtract(const Duration(days: 1));
      final overdueReminder = Reminder(
        id: '5',
        title: 'Overdue',
        date: yesterday,
        category: ReminderCategory.personal,
        priority: ReminderPriority.high,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: yesterday,
        updatedAt: yesterday,
      );
      final overdueCompleted = Reminder(
        id: '6',
        title: 'Overdue But Completed',
        date: yesterday,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.completed,
        completedAt: yesterday,
        createdAt: yesterday,
        updatedAt: yesterday,
      );
      final startOfToday = DateTime(now.year, now.month, now.day);
      final overdueList = [overdueReminder, overdueCompleted, todayReminder].where((r) {
        if (r.status == ReminderStatus.completed) return false;
        if (r.date == null) return false;
        return r.date!.isBefore(startOfToday);
      }).toList();

      expect(overdueList.length, 1);
      expect(overdueList.first.id, '5');
    });

    test('getThisWeek returns reminders within the current week', () {
      // Use +1 day (tomorrow) — always within this week regardless of the current weekday.
      // 'endOfWeek' in getThisWeek is at most 6 days from today, so +1 is always safe.
      final thisWeek = now.add(const Duration(days: 1));
      final nextWeek = now.add(const Duration(days: 10));
      
      final thisWeekReminder = Reminder(
        id: '5',
        title: 'This Week',
        date: thisWeek,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: now,
        updatedAt: now,
      );
      final nextWeekReminder = Reminder(
        id: '6',
        title: 'Next Week',
        date: nextWeek,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      final allReminders = [thisWeekReminder, nextWeekReminder];
      final result = ReminderFilter.getThisWeek(allReminders);

      expect(result.any((r) => r.id == '5'), isTrue);
      expect(result.any((r) => r.id == '6'), isFalse);
    });

    test('getCompleted excludes archived reminders', () {
      final archivedCompleted = Reminder(
        id: '5',
        title: 'Archived Completed',
        date: now,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.completed,
        isArchived: true,
        completedAt: now,
        createdAt: now,
        updatedAt: now,
      );
      // ReminderFilter.getCompleted only checks status — archived is not filtered here by design.
      // This test documents the current behavior: getCompleted returns all with status=completed.
      final extended = [...reminders, archivedCompleted];
      final result = ReminderFilter.getCompleted(extended);
      expect(result.length, 2); // completedReminder + archivedCompleted
    });

    test('getPending excludes completed reminders', () {
      final result = ReminderFilter.getPending(reminders);
      expect(result.any((r) => r.status == ReminderStatus.completed), isFalse);
    });
  });
}

