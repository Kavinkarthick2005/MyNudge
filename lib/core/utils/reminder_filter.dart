import '../../models/reminder.dart';
import '../../models/reminder_category.dart';
import '../../models/reminder_priority.dart';
import '../../models/reminder_status.dart';

class ReminderFilter {
  /// Normalize a stored DateTime to local time to avoid UTC/local mismatches on web.
  static DateTime _toLocalDate(DateTime dt) {
    final local = dt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  static List<Reminder> getToday(List<Reminder> reminders) {
    final now = DateTime.now();
    final todayLocal = DateTime(now.year, now.month, now.day);
    return reminders.where((r) {
      if (r.status == ReminderStatus.archived) return false;
      if (r.date == null) return false;
      final d = _toLocalDate(r.date!);
      return d.year == todayLocal.year &&
          d.month == todayLocal.month &&
          d.day == todayLocal.day;
    }).toList();
  }

  static List<Reminder> getTomorrow(List<Reminder> reminders) {
    final now = DateTime.now();
    final tomorrowLocal = DateTime(now.year, now.month, now.day + 1);
    return reminders.where((r) {
      if (r.status == ReminderStatus.archived) return false;
      if (r.date == null) return false;
      final d = _toLocalDate(r.date!);
      return d.year == tomorrowLocal.year &&
          d.month == tomorrowLocal.month &&
          d.day == tomorrowLocal.day;
    }).toList();
  }

  static List<Reminder> getThisWeek(List<Reminder> reminders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endOfWeek = today.add(Duration(days: 7 - today.weekday));

    return reminders.where((r) {
      if (r.status == ReminderStatus.archived) return false;
      if (r.date == null) return false;
      final d = _toLocalDate(r.date!);
      return !d.isBefore(today) && !d.isAfter(endOfWeek);
    }).toList();
  }

  static List<Reminder> getCompleted(List<Reminder> reminders) {
    return reminders.where((r) => r.status == ReminderStatus.completed).toList();
  }

  static List<Reminder> getPending(List<Reminder> reminders) {
    return reminders.where((r) => r.status == ReminderStatus.pending).toList();
  }

  static List<Reminder> getArchived(List<Reminder> reminders) {
    return reminders.where((r) => r.status == ReminderStatus.archived).toList();
  }

  static List<Reminder> getByCategory(List<Reminder> reminders, ReminderCategory category) {
    return reminders.where((r) => r.category == category).toList();
  }

  static List<Reminder> getByPriority(List<Reminder> reminders, ReminderPriority priority) {
    return reminders.where((r) => r.priority == priority).toList();
  }
}
