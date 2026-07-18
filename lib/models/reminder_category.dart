import 'package:hive/hive.dart';

part 'reminder_category.g.dart';

@HiveType(typeId: 1)
enum ReminderCategory {
  @HiveField(0) personal,
  @HiveField(1) fitness,
  @HiveField(2) coding,
  @HiveField(3) study,
  @HiveField(4) work,
  @HiveField(5) health,
  @HiveField(6) finance,
  @HiveField(7) shopping,
  @HiveField(8) travel,
  @HiveField(9) family,
  @HiveField(10) entertainment,
  @HiveField(11) custom,
}
