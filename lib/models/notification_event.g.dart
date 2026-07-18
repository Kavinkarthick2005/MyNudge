// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_event.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NotificationEventAdapter extends TypeAdapter<NotificationEvent> {
  @override
  final int typeId = 5;

  @override
  NotificationEvent read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NotificationEvent(
      id: fields[0] as String,
      title: fields[1] as String,
      triggeredAt: fields[2] as DateTime,
      action: fields[3] as String,
    );
  }

  @override
  void write(BinaryWriter writer, NotificationEvent obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.triggeredAt)
      ..writeByte(3)
      ..write(obj.action);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NotificationEventAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
