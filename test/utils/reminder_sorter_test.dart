import 'package:flutter_test/flutter_test.dart';
import 'package:my_nudge/core/utils/reminder_sorter.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';

void main() {
  group('ReminderSorter', () {
    final now = DateTime.now();
    
    final r1 = Reminder(
      id: '1',
      title: 'A',
      date: now.add(const Duration(days: 2)),
      hour: 10,
      minute: 0,
      category: ReminderCategory.personal,
      priority: ReminderPriority.low,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now.subtract(const Duration(days: 1)),
      updatedAt: now,
      isPinned: false,
    );
    
    final r2 = Reminder(
      id: '2',
      title: 'B',
      date: now.add(const Duration(days: 1)),
      hour: 9,
      minute: 0,
      category: ReminderCategory.work,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      completedAt: now,
      createdAt: now,
      updatedAt: now,
      isPinned: true,
    );
    
    final r3 = Reminder(
      id: '3',
      title: 'C',
      date: now.add(const Duration(days: 1)),
      hour: 11,
      minute: 0,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now.subtract(const Duration(days: 2)),
      updatedAt: now,
      isPinned: false,
    );

    test('sortByDate sorts correctly', () {
      final list = [r1, r2, r3];
      ReminderSorter.sortByDate(list);
      expect(list[0].id, '2'); // earlier date
      expect(list[1].id, '3'); // same date, later time
      expect(list[2].id, '1'); // latest date
    });

    test('sortByPriority sorts correctly (high to low)', () {
      final list = [r1, r2, r3];
      ReminderSorter.sortByPriority(list);
      expect(list[0].id, '2'); // high
      expect(list[1].id, '3'); // medium
      expect(list[2].id, '1'); // low
    });

    test('sortPinnedFirst sorts correctly', () {
      final list = [r1, r2, r3];
      ReminderSorter.sortPinnedFirst(list);
      expect(list[0].id, '2'); // pinned
    });

    test('sortIncompleteFirst sorts correctly', () {
      final list = [r1, r2, r3];
      ReminderSorter.sortIncompleteFirst(list);
      expect(list.last.id, '2'); // completed is pushed to the end
    });

    test('sortByTime sorts ascending by hour:minute', () {
      final now = DateTime.now();
      final tEarly = Reminder(
        id: 'early',
        title: 'Early',
        hour: 7, minute: 30,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: now,
        updatedAt: now,
      );
      final tLate = Reminder(
        id: 'late',
        title: 'Late',
        hour: 21, minute: 0,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: now,
        updatedAt: now,
      );
      final tNoTime = Reminder(
        id: 'no-time',
        title: 'No Time',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: now,
        updatedAt: now,
      );

      final list = [tLate, tNoTime, tEarly];
      ReminderSorter.sortByTime(list);

      expect(list.first.id, 'early');
      expect(list[1].id, 'late');
      expect(list.last.id, 'no-time'); // null hours sort to end
    });

    test('sortByCreatedAt descending (default) — newest first', () {
      final base = DateTime(2024, 1, 1);
      final oldest = Reminder(
        id: 'oldest',
        title: 'Oldest',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: base,
        updatedAt: base,
      );
      final newest = Reminder(
        id: 'newest',
        title: 'Newest',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: base.add(const Duration(days: 365)),
        updatedAt: base,
      );

      final list = [oldest, newest];
      ReminderSorter.sortByCreatedAt(list);

      expect(list.first.id, 'newest');
      expect(list.last.id, 'oldest');
    });

    test('sortByCreatedAt ascending — oldest first', () {
      final base = DateTime(2024, 1, 1);
      final oldest = Reminder(
        id: 'oldest',
        title: 'Oldest',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: base,
        updatedAt: base,
      );
      final newest = Reminder(
        id: 'newest',
        title: 'Newest',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: base.add(const Duration(days: 365)),
        updatedAt: base,
      );

      final list = [newest, oldest];
      ReminderSorter.sortByCreatedAt(list, ascending: true);

      expect(list.first.id, 'oldest');
      expect(list.last.id, 'newest');
    });

    test('sortIncompleteFirst with mixed states puts all completed at the end', () {
      final now = DateTime.now();
      makeReminder(String id, bool completed) => Reminder(
        id: id, title: id,
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: completed ? ReminderStatus.completed : ReminderStatus.pending,
        completedAt: completed ? now : null,
        createdAt: now,
        updatedAt: now,
      );

      final list = [
        makeReminder('p1', false),
        makeReminder('c1', true),
        makeReminder('p2', false),
        makeReminder('c2', true),
        makeReminder('p3', false),
      ];

      ReminderSorter.sortIncompleteFirst(list);

      // First 3 should all be pending
      expect(list.sublist(0, 3).every((r) => r.completedAt == null), isTrue);
      // Last 2 should all be completed
      expect(list.sublist(3).every((r) => r.completedAt != null), isTrue);
    });
  });
}

