import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hive/hive.dart';
import 'reminder_category.dart';
import 'reminder_priority.dart';
import 'reminder_repeat.dart';
import 'reminder_status.dart';

part 'reminder.freezed.dart';

@freezed
class Reminder with _$Reminder {
  const factory Reminder({
    @HiveField(0) required String id,
    @HiveField(1) required String title,
    @HiveField(2) String? description,
    @HiveField(3) DateTime? date,
    @HiveField(4) int? hour,
    @HiveField(5) int? minute,
    @HiveField(6) required ReminderCategory category,
    @HiveField(7) required ReminderPriority priority,
    @HiveField(8) required ReminderRepeat repeat,
    @HiveField(9) required ReminderStatus status,
    @HiveField(10) @Default([]) List<String> tags,
    @HiveField(11) @Default(false) bool isPinned,
    @HiveField(12) required DateTime createdAt,
    @HiveField(13) required DateTime updatedAt,
    @HiveField(14) int? color,
    @HiveField(15) String? icon,
    @HiveField(16) String? notes,
    @HiveField(17) @Default(true) bool notificationEnabled,
    @HiveField(18) @Default(true) bool vibrate,
    @HiveField(19) String? sound,
    @HiveField(20) @Default(false) bool isArchived,
    @HiveField(21) DateTime? completedAt,
    @HiveField(22) DateTime? lastTriggeredAt,
    @HiveField(23) String? cloudId,
    @HiveField(24) @Default(false) bool voiceAnnouncement,
    @HiveField(25) @Default(10) int voiceRepeatInterval, // 5, 10, 15, 30 seconds
    @HiveField(26) @Default(60) int voiceMaxDuration, // 30, 60, 120, 0 for infinite
  }) = _Reminder;
  
  const Reminder._();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'date': date?.toIso8601String(),
      'hour': hour,
      'minute': minute,
      'category': {'name': category.name},
      'priority': {'name': priority.name},
      'repeat': {'name': repeat.name},
      'status': {'name': status.name},
      'tags': tags,
      'isPinned': isPinned,
      'color': color,
      'icon': icon,
      'isArchived': isArchived,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notificationEnabled': notificationEnabled,
      'vibrate': vibrate,
      'sound': sound,
      'completedAt': completedAt?.toIso8601String(),
      'lastTriggeredAt': lastTriggeredAt?.toIso8601String(),
      'cloudId': cloudId,
      'voiceAnnouncement': voiceAnnouncement,
      'voiceRepeatInterval': voiceRepeatInterval,
      'voiceMaxDuration': voiceMaxDuration,
    };
  }

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : null,
      hour: json['hour'] as int?,
      minute: json['minute'] as int?,
      category: ReminderCategory.values.firstWhere(
        (e) => e.name == (json['category']?['name'] ?? json['category']),
        orElse: () => ReminderCategory.personal,
      ),
      priority: ReminderPriority.values.firstWhere(
        (e) => e.name == (json['priority']?['name'] ?? json['priority']),
        orElse: () => ReminderPriority.medium,
      ),
      repeat: ReminderRepeat.values.firstWhere(
        (e) => e.name == (json['repeat']?['name'] ?? json['repeat']),
        orElse: () => ReminderRepeat.none,
      ),
      status: ReminderStatus.values.firstWhere(
        (e) => e.name == (json['status']?['name'] ?? json['status']),
        orElse: () => ReminderStatus.pending,
      ),
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      isPinned: json['isPinned'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt'] as String) : DateTime.now(),
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt'] as String) : DateTime.now(),
      color: json['color'] as int?,
      icon: json['icon'] as String?,
      notes: json['notes'] as String?,
      notificationEnabled: json['notificationEnabled'] as bool? ?? true,
      vibrate: json['vibrate'] as bool? ?? true,
      sound: json['sound'] as String?,
      isArchived: json['isArchived'] as bool? ?? false,
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt'] as String) : null,
      lastTriggeredAt: json['lastTriggeredAt'] != null ? DateTime.parse(json['lastTriggeredAt'] as String) : null,
      cloudId: json['cloudId'] as String?,
      voiceAnnouncement: json['voiceAnnouncement'] as bool? ?? false,
      voiceRepeatInterval: json['voiceRepeatInterval'] as int? ?? 10,
      voiceMaxDuration: json['voiceMaxDuration'] as int? ?? 60,
    );
  }
}
