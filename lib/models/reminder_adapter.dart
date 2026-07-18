import 'package:hive/hive.dart';
import 'reminder.dart';
import 'reminder_category.dart';
import 'reminder_priority.dart';
import 'reminder_repeat.dart';
import 'reminder_status.dart';

class ReminderAdapter extends TypeAdapter<Reminder> {
  @override
  final int typeId = 0;

  @override
  Reminder read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Reminder(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String?,
      date: fields[3] as DateTime?,
      hour: fields[4] as int?,
      minute: fields[5] as int?,
      category: fields[6] as ReminderCategory,
      priority: fields[7] as ReminderPriority,
      repeat: fields[8] as ReminderRepeat,
      status: fields[9] as ReminderStatus,
      tags: (fields[10] as List?)?.cast<String>() ?? const [],
      isPinned: fields[11] as bool? ?? false,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
      color: fields[14] as int?,
      icon: fields[15] as String?,
      notes: fields[16] as String?,
      notificationEnabled: fields[17] as bool? ?? true,
      vibrate: fields[18] as bool? ?? true,
      sound: fields[19] as String?,
      isArchived: fields[20] as bool? ?? false,
      completedAt: fields[21] as DateTime?,
      lastTriggeredAt: fields[22] as DateTime?,
      cloudId: fields[23] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Reminder obj) {
    writer
      ..writeByte(24)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.hour)
      ..writeByte(5)
      ..write(obj.minute)
      ..writeByte(6)
      ..write(obj.category)
      ..writeByte(7)
      ..write(obj.priority)
      ..writeByte(8)
      ..write(obj.repeat)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.tags)
      ..writeByte(11)
      ..write(obj.isPinned)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.color)
      ..writeByte(15)
      ..write(obj.icon)
      ..writeByte(16)
      ..write(obj.notes)
      ..writeByte(17)
      ..write(obj.notificationEnabled)
      ..writeByte(18)
      ..write(obj.vibrate)
      ..writeByte(19)
      ..write(obj.sound)
      ..writeByte(20)
      ..write(obj.isArchived)
      ..writeByte(21)
      ..write(obj.completedAt)
      ..writeByte(22)
      ..write(obj.lastTriggeredAt)
      ..writeByte(23)
      ..write(obj.cloudId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
