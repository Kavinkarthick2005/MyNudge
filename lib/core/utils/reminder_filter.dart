import '../../models/reminder.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_priority.dart';
import '../../models/reminder_status.dart';

class ReminderFilter {
  static List<Reminder> getToday(List<Reminder> reminders) {
    final now = DateTime.now();
    return reminders.where((r) {
      if (r.date == null) return false;
      return r.date!.year == now.year &&
          r.date!.month == now.month &&
          r.date!.day == now.day;
    }).toList();
  }

  static List<Reminder> getTomorrow(List<Reminder> reminders) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return reminders.where((r) {
      if (r.date == null) return false;
      return r.date!.year == tomorrow.year &&
          r.date!.month == tomorrow.month &&
          r.date!.day == tomorrow.day;
    }).toList();
  }

  static List<Reminder> getThisWeek(List<Reminder> reminders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endOfWeek = today.add(Duration(days: 7 - today.weekday));
    
    return reminders.where((r) {
      if (r.date == null) return false;
      return r.date!.isAfter(today.subtract(const Duration(days: 1))) && 
             r.date!.isBefore(endOfWeek.add(const Duration(days: 1)));
    }).toList();
  }

  static List<Reminder> getCompleted(List<Reminder> reminders) {
    return reminders.where((r) => r.status == ReminderStatus.completed).toList();
  }

  static List<Reminder> getPending(List<Reminder> reminders) {
    return reminders.where((r) => r.status == ReminderStatus.pending).toList();
  }

  static List<Reminder> getByCategory(List<Reminder> reminders, ReminderCategory category) {
    return reminders.where((r) => r.category == category).toList();
  }

  static List<Reminder> getByPriority(List<Reminder> reminders, ReminderPriority priority) {
    return reminders.where((r) => r.priority == priority).toList();
  }
}
