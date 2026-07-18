import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/reminder.dart';
import '../../../services/reminder_repository.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  throw UnimplementedError('Initialize ReminderRepository and override this provider in main.dart');
});

final reminderListProvider = NotifierProvider<ReminderListNotifier, List<Reminder>>(ReminderListNotifier.new);

class ReminderListNotifier extends Notifier<List<Reminder>> {
  late final ReminderRepository _repository;

  @override
  List<Reminder> build() {
    _repository = ref.watch(reminderRepositoryProvider);
    return _repository.getAllReminders();
  }

  Future<void> addReminder(Reminder reminder) async {
    await _repository.addReminder(reminder);
    state = _repository.getAllReminders();
  }

  Future<void> updateReminder(Reminder reminder) async {
    await _repository.updateReminder(reminder);
    state = _repository.getAllReminders();
  }

  Future<void> deleteReminder(String id) async {
    await _repository.deleteReminder(id);
    state = _repository.getAllReminders();
  }

  Future<void> toggleCompleted(String id) async {
    await _repository.toggleCompleted(id);
    state = _repository.getAllReminders();
  }

  Future<void> togglePinned(String id) async {
    await _repository.togglePinned(id);
    state = _repository.getAllReminders();
  }

  Future<void> archiveReminder(String id) async {
    await _repository.archiveReminder(id);
    state = _repository.getAllReminders();
  }

  Future<void> restoreReminder(String id) async {
    await _repository.restoreReminder(id);
    state = _repository.getAllReminders();
  }
  
  Future<void> deleteCompleted() async {
    await _repository.deleteCompleted();
    state = _repository.getAllReminders();
  }
}
