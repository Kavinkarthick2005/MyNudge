import 'package:hive/hive.dart';

part 'reminder_repeat.g.dart';

@HiveType(typeId: 3)
enum ReminderRepeat {
  @HiveField(0) none,
  @HiveField(1) daily,
  @HiveField(2) weekdays,
  @HiveField(3) weekends,
  @HiveField(4) weekly,
  @HiveField(5) monthly,
  @HiveField(6) yearly,
  @HiveField(7) custom,
}
