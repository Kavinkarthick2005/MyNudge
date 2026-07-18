import 'package:hive/hive.dart';

part 'reminder_priority.g.dart';

@HiveType(typeId: 2)
enum ReminderPriority {
  @HiveField(0) low,
  @HiveField(1) medium,
  @HiveField(2) high,
  @HiveField(3) critical,
}
