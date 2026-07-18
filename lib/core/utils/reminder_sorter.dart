import '../../models/reminder.dart';

class ReminderSorter {
  static void sortByDate(List<Reminder> reminders, {bool ascending = true}) {
    reminders.sort((a, b) {
      if (a.date == null && b.date == null) return 0;
      if (a.date == null) return 1;
      if (b.date == null) return -1;
      return ascending ? a.date!.compareTo(b.date!) : b.date!.compareTo(a.date!);
    });
  }

  static void sortByTime(List<Reminder> reminders, {bool ascending = true}) {
    reminders.sort((a, b) {
      if (a.hour == null && b.hour == null) return 0;
      if (a.hour == null) return 1;
      if (b.hour == null) return -1;
      
      int timeA = (a.hour! * 60) + (a.minute ?? 0);
      int timeB = (b.hour! * 60) + (b.minute ?? 0);
      return ascending ? timeA.compareTo(timeB) : timeB.compareTo(timeA);
    });
  }

  static void sortByPriority(List<Reminder> reminders, {bool ascending = false}) {
    reminders.sort((a, b) {
      // Priority enum usually maps from lowest to highest via index
      final priorityA = a.priority.index;
      final priorityB = b.priority.index;
      return ascending ? priorityA.compareTo(priorityB) : priorityB.compareTo(priorityA);
    });
  }

  static void sortByCreatedAt(List<Reminder> reminders, {bool ascending = false}) {
    reminders.sort((a, b) {
      return ascending 
          ? a.createdAt.compareTo(b.createdAt)
          : b.createdAt.compareTo(a.createdAt);
    });
  }

  static void sortPinnedFirst(List<Reminder> reminders) {
    reminders.sort((a, b) {
      if (a.isPinned && !b.isPinned) return -1;
      if (!a.isPinned && b.isPinned) return 1;
      return 0;
    });
  }

  static void sortIncompleteFirst(List<Reminder> reminders) {
    reminders.sort((a, b) {
      final aCompleted = a.completedAt != null;
      final bCompleted = b.completedAt != null;
      if (!aCompleted && bCompleted) return -1;
      if (aCompleted && !bCompleted) return 1;
      return 0;
    });
  }
}
