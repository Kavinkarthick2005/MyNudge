import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';
import 'package:my_nudge/models/reminder_adapter.dart';
import 'package:my_nudge/services/reminder_repository.dart';
import 'package:my_nudge/services/notification_service.dart';
import 'package:my_nudge/services/home_widget_service.dart';

class MockNotificationService extends Mock implements NotificationService {}
class MockHomeWidgetService extends Mock implements HomeWidgetService {}

void main() {
  late ReminderRepository repository;
  late MockNotificationService mockNotificationService;
  late MockHomeWidgetService mockHomeWidgetService;
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    try {
      Hive.registerAdapter(ReminderCategoryAdapter());
      Hive.registerAdapter(ReminderPriorityAdapter());
      Hive.registerAdapter(ReminderRepeatAdapter());
      Hive.registerAdapter(ReminderStatusAdapter());
      Hive.registerAdapter(ReminderAdapter());
    } catch (_) {}
    
    registerFallbackValue(
      Reminder(
        id: 'fallback',
        title: 'fallback',
        category: ReminderCategory.personal,
        priority: ReminderPriority.medium,
        repeat: ReminderRepeat.none,
        status: ReminderStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
  });

  tearDownAll(() async {
    await Hive.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  setUp(() async {
    mockNotificationService = MockNotificationService();
    mockHomeWidgetService = MockHomeWidgetService();

    when(() => mockNotificationService.scheduleReminder(any())).thenAnswer((_) async {});
    when(() => mockNotificationService.cancelReminder(any())).thenAnswer((_) async {});
    when(() => mockHomeWidgetService.updateWidgets(any())).thenAnswer((_) async {});

    repository = ReminderRepository(mockNotificationService, mockHomeWidgetService);
    await repository.init();
    await repository.deleteAll();
    
    clearInteractions(mockNotificationService);
    clearInteractions(mockHomeWidgetService);
  });

  test('addReminder adds a reminder and updates widgets', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test Reminder',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);

    final all = repository.getAllReminders();
    expect(all.length, 1);
    expect(all.first.id, '1');

    verify(() => mockNotificationService.scheduleReminder(any())).called(1);
    verify(() => mockHomeWidgetService.updateWidgets(any())).called(1);
  });
  
  test('updateReminder updates an existing reminder', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test Reminder',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    
    final updated = reminder.copyWith(title: 'Updated Title');
    await repository.updateReminder(updated);
    
    final fetched = repository.getReminder('1');
    expect(fetched?.title, 'Updated Title');
    
    verify(() => mockNotificationService.cancelReminder('1')).called(1);
    verify(() => mockNotificationService.scheduleReminder(any())).called(2);
  });
  
  test('deleteReminder removes reminder and cancels notification', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test',
      category: ReminderCategory.personal,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    await repository.deleteReminder('1');
    
    expect(repository.getReminder('1'), isNull);
    verify(() => mockNotificationService.cancelReminder('1')).called(1);
  });
  
  test('searchReminders returns matching items', () async {
    await repository.addReminder(Reminder(
      id: '1',
      title: 'Buy Groceries',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
    await repository.addReminder(Reminder(
      id: '2',
      title: 'Do Homework',
      category: ReminderCategory.work,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
    
    final results = repository.searchReminders('grocer');
    expect(results.length, 1);
    expect(results.first.title, 'Buy Groceries');
  });

  test('toggleCompleted marks pending as completed and vice versa', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test',
      category: ReminderCategory.personal,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    await repository.toggleCompleted('1');
    
    var fetched = repository.getReminder('1');
    expect(fetched?.status, ReminderStatus.completed);
    expect(fetched?.completedAt, isNotNull);
    
    await repository.toggleCompleted('1');
    fetched = repository.getReminder('1');
    expect(fetched?.status, ReminderStatus.pending);
    expect(fetched?.completedAt, isNull);
  });

  test('Backup Verification Test: export and import sequence', () async {
    final r1 = Reminder(
      id: 'uuid-1',
      title: 'Backup 1',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final r2 = Reminder(
      id: 'uuid-2',
      title: 'Backup 2',
      category: ReminderCategory.work,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.daily,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(r1);
    await repository.addReminder(r2);
    
    final jsonBackup = repository.exportReminders();
    expect(jsonBackup, isNotEmpty);
    
    await repository.deleteAll();
    expect(repository.getAllReminders(), isEmpty);
    
    final importedCount = await repository.importReminders(jsonBackup);
    expect(importedCount, 2);
    
    final all = repository.getAllReminders();
    expect(all.length, 2);
    expect(all.any((r) => r.id == 'uuid-1'), isTrue);
    expect(all.any((r) => r.id == 'uuid-2'), isTrue);
    
    verify(() => mockNotificationService.scheduleReminder(any())).called(greaterThanOrEqualTo(2));
    verify(() => mockHomeWidgetService.updateWidgets(any())).called(greaterThanOrEqualTo(1));
  });
  
  test('importReminders rejects malformed JSON', () async {
    expect(() => repository.importReminders('[{invalid json}]'), throwsA(isA<FormatException>()));
  });

  test('importReminders prevents duplicate UUIDs', () async {
    final r1 = Reminder(
      id: 'uuid-dup',
      title: 'Original',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await repository.addReminder(r1);

    final jsonBackup = repository.exportReminders();
    final count = await repository.importReminders(jsonBackup);
    
    expect(count, 0);
    expect(repository.getAllReminders().length, 1);
  });

  test('archiveReminder sets isArchived and status, restoreReminder reverses it', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Archive Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    await repository.archiveReminder('1');

    var fetched = repository.getReminder('1');
    expect(fetched?.isArchived, isTrue);
    expect(fetched?.status, ReminderStatus.archived);

    await repository.restoreReminder('1');
    fetched = repository.getReminder('1');
    expect(fetched?.isArchived, isFalse);
    expect(fetched?.status, ReminderStatus.pending);
  });

  test('restoreReminder on a completed-then-archived reminder restores as completed', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Completed Then Archived',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    await repository.toggleCompleted('1');
    await repository.archiveReminder('1');
    await repository.restoreReminder('1');

    final fetched = repository.getReminder('1');
    expect(fetched?.isArchived, isFalse);
    // completedAt is non-null, so status should restore to completed
    expect(fetched?.status, ReminderStatus.completed);
  });

  test('togglePinned toggles isPinned state', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Pin Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await repository.addReminder(reminder);
    expect(repository.getReminder('1')?.isPinned, isFalse);

    await repository.togglePinned('1');
    expect(repository.getReminder('1')?.isPinned, isTrue);

    await repository.togglePinned('1');
    expect(repository.getReminder('1')?.isPinned, isFalse);
  });

  test('deleteCompleted removes only completed reminders', () async {
    await repository.addReminder(Reminder(
      id: 'pending-1',
      title: 'Keep Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));
    await repository.addReminder(Reminder(
      id: 'completed-1',
      title: 'Delete Me',
      category: ReminderCategory.work,
      priority: ReminderPriority.low,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      completedAt: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    await repository.deleteCompleted();

    final all = repository.getAllReminders();
    expect(all.length, 1);
    expect(all.first.id, 'pending-1');
    verify(() => mockNotificationService.cancelReminder('completed-1')).called(1);
  });

  test('getToday returns only today reminders excluding archived', () async {
    final now = DateTime.now();
    await repository.addReminder(Reminder(
      id: 'today-1',
      title: 'Today Reminder',
      date: now,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    ));
    await repository.addReminder(Reminder(
      id: 'tomorrow-1',
      title: 'Tomorrow Reminder',
      date: now.add(const Duration(days: 1)),
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    ));
    // Archived today reminder — should not appear
    await repository.addReminder(Reminder(
      id: 'today-archived',
      title: 'Today Archived',
      date: now,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.archived,
      isArchived: true,
      createdAt: now,
      updatedAt: now,
    ));

    final todayList = repository.getToday();
    expect(todayList.length, 1);
    expect(todayList.first.id, 'today-1');
  });

  test('getUpcoming returns reminders after today, excluding archived', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    await repository.addReminder(Reminder(
      id: 'future-1',
      title: 'Future Reminder',
      date: today.add(const Duration(days: 3)),
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    ));
    await repository.addReminder(Reminder(
      id: 'today-1',
      title: 'Today',
      // Use start-of-day (midnight) — getUpcoming checks isAfter(today) which
      // is strictly after midnight, so exactly midnight is excluded. ✓
      date: today,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: now,
      updatedAt: now,
    ));

    final upcoming = repository.getUpcoming();
    expect(upcoming.any((r) => r.id == 'future-1'), isTrue);
    expect(upcoming.any((r) => r.id == 'today-1'), isFalse);
  });

  test('getOverdue returns pending reminders before today, excluding archived and completed', () async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    await repository.addReminder(Reminder(
      id: 'overdue-1',
      title: 'Overdue Pending',
      date: yesterday,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: yesterday,
      updatedAt: yesterday,
    ));
    await repository.addReminder(Reminder(
      id: 'overdue-completed',
      title: 'Overdue Completed',
      date: yesterday,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      completedAt: yesterday,
      createdAt: yesterday,
      updatedAt: yesterday,
    ));
    await repository.addReminder(Reminder(
      id: 'overdue-archived',
      title: 'Overdue Archived',
      date: yesterday,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.archived,
      isArchived: true,
      createdAt: yesterday,
      updatedAt: yesterday,
    ));

    final overdue = repository.getOverdue();
    expect(overdue.length, 1);
    expect(overdue.first.id, 'overdue-1');
  });

  test('searchReminders matches by description', () async {
    await repository.addReminder(Reminder(
      id: '1',
      title: 'Meeting',
      description: 'discuss quarterly targets',
      category: ReminderCategory.work,
      priority: ReminderPriority.high,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    final results = repository.searchReminders('quarterly');
    expect(results.length, 1);
    expect(results.first.id, '1');
  });

  test('searchReminders matches by tags', () async {
    await repository.addReminder(Reminder(
      id: '1',
      title: 'Workout',
      tags: ['health', 'fitness'],
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    final results = repository.searchReminders('fitness');
    expect(results.length, 1);
    expect(results.first.id, '1');
  });

  test('searchReminders matches by notes', () async {
    await repository.addReminder(Reminder(
      id: '1',
      title: 'Study',
      notes: 'Review chapter 5 thoroughly',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    ));

    final results = repository.searchReminders('chapter 5');
    expect(results.length, 1);
    expect(results.first.id, '1');
  });

  test('searchReminders empty query returns all', () async {
    await repository.addReminder(Reminder(
      id: '1', title: 'A',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(), updatedAt: DateTime.now(),
    ));
    await repository.addReminder(Reminder(
      id: '2', title: 'B',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(), updatedAt: DateTime.now(),
    ));

    final results = repository.searchReminders('');
    expect(results.length, 2);
  });

  test('Large Backup Verification Test: 20 reminders — export → delete → import → verify', () async {
    final now = DateTime.now();
    // Create 20 diverse reminders
    final reminders = List.generate(20, (i) => Reminder(
      id: 'large-uuid-$i',
      title: 'Reminder $i',
      description: i.isEven ? 'Description $i' : null,
      date: now.add(Duration(days: i)),
      hour: i % 24,
      minute: (i * 3) % 60,
      tags: i % 3 == 0 ? ['tag-$i'] : [],
      notes: i % 5 == 0 ? 'Note $i' : null,
      category: ReminderCategory.values[i % ReminderCategory.values.length],
      priority: ReminderPriority.values[i % ReminderPriority.values.length],
      repeat: i % 4 == 0 ? ReminderRepeat.daily : ReminderRepeat.none,
      status: ReminderStatus.pending,
      isPinned: i % 7 == 0,
      createdAt: now,
      updatedAt: now,
    ));

    for (final r in reminders) {
      await repository.addReminder(r);
    }
    expect(repository.getAllReminders().length, 20);

    final jsonBackup = repository.exportReminders();
    expect(jsonBackup, isNotEmpty);

    await repository.deleteAll();
    expect(repository.getAllReminders(), isEmpty);

    clearInteractions(mockNotificationService);
    clearInteractions(mockHomeWidgetService);

    final importedCount = await repository.importReminders(jsonBackup);
    expect(importedCount, 20);

    final all = repository.getAllReminders();
    expect(all.length, 20);

    // Verify all UUIDs are preserved
    for (int i = 0; i < 20; i++) {
      expect(all.any((r) => r.id == 'large-uuid-$i'), isTrue,
          reason: 'UUID large-uuid-$i should be present after import');
    }

    // Notifications rescheduled for pending reminders with time
    verify(() => mockNotificationService.scheduleReminder(any()))
        .called(greaterThanOrEqualTo(1));
    // Widget updated after import
    verify(() => mockHomeWidgetService.updateWidgets(any())).called(greaterThanOrEqualTo(1));
  });
}
