import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';
import 'package:my_nudge/services/reminder_repository.dart';
import 'package:my_nudge/features/reminder/providers/reminder_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MockReminderRepository extends Mock implements ReminderRepository {}

void main() {
  late MockReminderRepository mockRepository;
  late ProviderContainer container;

  setUpAll(() {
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

  setUp(() {
    mockRepository = MockReminderRepository();
    
    container = ProviderContainer(
      overrides: [
        reminderRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('initial state is fetched from repository', () {
    when(() => mockRepository.getAllReminders()).thenReturn([]);
    
    final state = container.read(reminderListProvider);
    expect(state, isEmpty);
    verify(() => mockRepository.getAllReminders()).called(1);
  });

  test('addReminder updates state', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    when(() => mockRepository.getAllReminders()).thenReturn([]);
    when(() => mockRepository.addReminder(any())).thenAnswer((_) async {});
    
    // Initial read
    container.read(reminderListProvider);
    
    // Change mock return for the subsequent fetch
    when(() => mockRepository.getAllReminders()).thenReturn([reminder]);

    await container.read(reminderListProvider.notifier).addReminder(reminder);
    
    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.id, '1');
    verify(() => mockRepository.addReminder(any())).called(1);
  });
  
  test('toggleCompleted updates state', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Test',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    when(() => mockRepository.getAllReminders()).thenReturn([]);
    when(() => mockRepository.toggleCompleted('1')).thenAnswer((_) async {});
    
    // Initial read
    container.read(reminderListProvider);
    
    // Subsequent fetch
    when(() => mockRepository.getAllReminders()).thenReturn([reminder]);

    await container.read(reminderListProvider.notifier).toggleCompleted('1');
    
    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.status, ReminderStatus.completed);
    verify(() => mockRepository.toggleCompleted('1')).called(1);
  });

  test('deleteReminder updates state', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Delete Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    when(() => mockRepository.getAllReminders()).thenReturn([reminder]);
    when(() => mockRepository.deleteReminder('1')).thenAnswer((_) async {});

    container.read(reminderListProvider);

    when(() => mockRepository.getAllReminders()).thenReturn([]);

    await container.read(reminderListProvider.notifier).deleteReminder('1');

    final state = container.read(reminderListProvider);
    expect(state, isEmpty);
    verify(() => mockRepository.deleteReminder('1')).called(1);
  });

  test('archiveReminder updates state', () async {
    final original = Reminder(
      id: '1',
      title: 'Archive Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final archived = original.copyWith(isArchived: true, status: ReminderStatus.archived);

    when(() => mockRepository.getAllReminders()).thenReturn([original]);
    when(() => mockRepository.archiveReminder('1')).thenAnswer((_) async {});

    container.read(reminderListProvider);

    when(() => mockRepository.getAllReminders()).thenReturn([archived]);

    await container.read(reminderListProvider.notifier).archiveReminder('1');

    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.isArchived, isTrue);
    expect(state.first.status, ReminderStatus.archived);
    verify(() => mockRepository.archiveReminder('1')).called(1);
  });

  test('restoreReminder updates state', () async {
    final archived = Reminder(
      id: '1',
      title: 'Restore Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.archived,
      isArchived: true,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final restored = archived.copyWith(isArchived: false, status: ReminderStatus.pending);

    when(() => mockRepository.getAllReminders()).thenReturn([archived]);
    when(() => mockRepository.restoreReminder('1')).thenAnswer((_) async {});

    container.read(reminderListProvider);

    when(() => mockRepository.getAllReminders()).thenReturn([restored]);

    await container.read(reminderListProvider.notifier).restoreReminder('1');

    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.isArchived, isFalse);
    expect(state.first.status, ReminderStatus.pending);
    verify(() => mockRepository.restoreReminder('1')).called(1);
  });

  test('deleteCompleted updates state to remove only completed reminders', () async {
    final pending = Reminder(
      id: 'p1',
      title: 'Keep Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final completed = Reminder(
      id: 'c1',
      title: 'Remove Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.completed,
      completedAt: DateTime.now(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    when(() => mockRepository.getAllReminders()).thenReturn([pending, completed]);
    when(() => mockRepository.deleteCompleted()).thenAnswer((_) async {});

    container.read(reminderListProvider);

    when(() => mockRepository.getAllReminders()).thenReturn([pending]);

    await container.read(reminderListProvider.notifier).deleteCompleted();

    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.id, 'p1');
    verify(() => mockRepository.deleteCompleted()).called(1);
  });

  test('togglePinned updates state', () async {
    final reminder = Reminder(
      id: '1',
      title: 'Pin Me',
      category: ReminderCategory.personal,
      priority: ReminderPriority.medium,
      repeat: ReminderRepeat.none,
      status: ReminderStatus.pending,
      isPinned: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final pinned = reminder.copyWith(isPinned: true);

    when(() => mockRepository.getAllReminders()).thenReturn([reminder]);
    when(() => mockRepository.togglePinned('1')).thenAnswer((_) async {});

    container.read(reminderListProvider);

    when(() => mockRepository.getAllReminders()).thenReturn([pinned]);

    await container.read(reminderListProvider.notifier).togglePinned('1');

    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.isPinned, isTrue);
    verify(() => mockRepository.togglePinned('1')).called(1);
  });
}

