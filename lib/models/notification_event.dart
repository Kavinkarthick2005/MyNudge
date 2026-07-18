import 'package:hive/hive.dart';

part 'notification_event.g.dart';

@HiveType(typeId: 5)
class NotificationEvent {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final DateTime triggeredAt;

  @HiveField(3)
  final String action; // 'Fired', 'Opened', 'Snoozed', 'Completed', 'Dismissed'

  NotificationEvent({
    required this.id,
    required this.title,
    required this.triggeredAt,
    required this.action,
  });
}
