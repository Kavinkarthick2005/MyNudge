import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:my_nudge/models/reminder.dart';
import 'package:my_nudge/models/reminder_category.dart';
import 'package:my_nudge/models/reminder_priority.dart';
import 'package:my_nudge/models/reminder_repeat.dart';
import 'package:my_nudge/models/reminder_status.dart';
import 'package:my_nudge/services/reminder_repository.dart';
import 'package:my_nudge/features/reminder/providers/reminder_provider.dart';

class MockReminderRepository extends Mock implements ReminderRepository {}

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

  late MockReminderRepository mockRepository;
  late ProviderContainer container;

  setUpAll(() {});

  setUp(() {
    mockRepository = MockReminderRepository();
    
    when(() => mockRepository.getAllReminders()).thenReturn([]);
    
    container = ProviderContainer(
      overrides: [
        reminderRepositoryProvider.overrideWithValue(mockRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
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

  test('initial state should load reminders from repository', () {
    final r1 = createTestReminder('1', 'Test 1');
    when(() => mockRepository.getAllReminders()).thenReturn([r1]);
    
    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    expect(state.first.title, 'Test 1');
    verify(() => mockRepository.getAllReminders()).called(1);
  });

  test('addReminder updates state', () async {
    final r1 = createTestReminder('1', 'Test 1');
    
    when(() => mockRepository.addReminder(any())).thenAnswer((_) async {});
    when(() => mockRepository.getAllReminders()).thenReturn([r1]);
    
    await container.read(reminderListProvider.notifier).addReminder(r1);
    
    final state = container.read(reminderListProvider);
    expect(state.length, 1);
    verify(() => mockRepository.addReminder(r1)).called(1);
    // 1 for initial build, 1 for update
    verify(() => mockRepository.getAllReminders()).called(2);
  });
  
  test('toggleCompleted updates state', () async {
    final r1 = createTestReminder('1', 'Test 1').copyWith(status: ReminderStatus.completed);
    
    when(() => mockRepository.toggleCompleted('1')).thenAnswer((_) async {});
    when(() => mockRepository.getAllReminders()).thenReturn([r1]);
    
    await container.read(reminderListProvider.notifier).toggleCompleted('1');
    
    final state = container.read(reminderListProvider);
    expect(state.first.status, ReminderStatus.completed);
    verify(() => mockRepository.toggleCompleted('1')).called(1);
  });
}
