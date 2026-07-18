import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';
import 'package:my_nudge/services/reminder_repository.dart';
import 'package:my_nudge/services/notification_service.dart';
import 'package:my_nudge/services/home_widget_service.dart';
import 'package:my_nudge/models/reminder_adapter.dart';
import 'dart:io';
import 'dart:convert';

class MockNotificationService extends Mock implements NotificationService {}
class MockHomeWidgetService extends Mock implements HomeWidgetService {}

void main() {
  registerFallbackValue(Reminder(
    id: 'dummy',
    title: 'dummy',
    category: ReminderCategory.personal,
    priority: ReminderPriority.medium,
    repeat: ReminderRepeat.none,
    status: ReminderStatus.pending,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
  ));

  late ReminderRepository repository;
  late MockNotificationService mockNotificationService;
  late MockHomeWidgetService mockHomeWidgetService;
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('hive_test');
    Hive.init(tempDir.path);
    
    if (!Hive.isAdapterRegistered(ReminderCategoryAdapter().typeId)) Hive.registerAdapter(ReminderCategoryAdapter());
    if (!Hive.isAdapterRegistered(ReminderPriorityAdapter().typeId)) Hive.registerAdapter(ReminderPriorityAdapter());
    if (!Hive.isAdapterRegistered(ReminderRepeatAdapter().typeId)) Hive.registerAdapter(ReminderRepeatAdapter());
    if (!Hive.isAdapterRegistered(ReminderStatusAdapter().typeId)) Hive.registerAdapter(ReminderStatusAdapter());
    if (!Hive.isAdapterRegistered(ReminderAdapter().typeId)) Hive.registerAdapter(ReminderAdapter());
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
    await repository.clearAll();
    
    clearInteractions(mockNotificationService);
    clearInteractions(mockHomeWidgetService);
  });

  Reminder createTestReminder(String id, String title) {
    return Reminder(
      id: id,
      title: title,
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime(2026, 1, 1),
      updatedAt: DateTime(2026, 1, 1),
    );
  }

  group('CRUD Operations', () {
    test('should add a reminder and schedule notification', () async {
      final reminder = createTestReminder('1', 'Buy milk');
      
      await repository.addReminder(reminder);
      
      final fetched = repository.getReminder('1');
      expect(fetched?.title, 'Buy milk');
      verify(() => mockNotificationService.scheduleReminder(any())).called(1);
      verify(() => mockHomeWidgetService.updateWidgets(any())).called(1);
    });

    test('should update a reminder and reschedule notification', () async {
      final reminder = createTestReminder('1', 'Buy milk');
      await repository.addReminder(reminder);
      
      final updatedReminder = reminder.copyWith(title: 'Buy almond milk');
      await repository.updateReminder(updatedReminder);
      
      final fetched = repository.getReminder('1');
      expect(fetched?.title, 'Buy almond milk');
      verify(() => mockNotificationService.cancelReminder('1')).called(1);
      verify(() => mockNotificationService.scheduleReminder(any())).called(2);
    });

    test('should delete a reminder and cancel notification', () async {
      final reminder = createTestReminder('1', 'Buy milk');
      await repository.addReminder(reminder);
      
      await repository.deleteReminder('1');
      
      final fetched = repository.getReminder('1');
      expect(fetched, isNull);
      verify(() => mockNotificationService.cancelReminder('1')).called(1);
    });

    test('should toggle completion status', () async {
      final reminder = createTestReminder('1', 'Buy milk');
      await repository.addReminder(reminder);
      
      await repository.toggleCompleted('1');
      
      final fetched = repository.getReminder('1');
      expect(fetched?.status, ReminderStatus.completed);
      verify(() => mockNotificationService.cancelReminder('1')).called(1);
    });
  });

  group('Backup & Restore Edge Cases', () {
    test('should reject duplicate UUID on import', () async {
      final reminder = createTestReminder('1', 'Buy milk');
      await repository.addReminder(reminder);

      final jsonStr = '[${jsonEncode(reminder.toJson())}]';
      final result = await repository.importReminders(jsonStr);
      
      expect(result, 0);
    });

    test('should handle corrupted JSON on import', () async {
      final corruptedJson = 'INVALID_JSON_STRING';
      
      expect(
        () async => await repository.importReminders(corruptedJson),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
