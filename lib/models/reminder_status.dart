import 'package:hive/hive.dart';

part 'reminder_status.g.dart';

@HiveType(typeId: 4)
enum ReminderStatus {
  @HiveField(0) pending,
  @HiveField(1) completed,
  @HiveField(2) missed,
  @HiveField(3) archived,
}
