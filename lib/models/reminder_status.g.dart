// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_status.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderStatusAdapter extends TypeAdapter<ReminderStatus> {
  @override
  final int typeId = 4;

  @override
  ReminderStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderStatus.pending;
      case 1:
        return ReminderStatus.completed;
      case 2:
        return ReminderStatus.missed;
      case 3:
        return ReminderStatus.archived;
      default:
        return ReminderStatus.pending;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderStatus obj) {
    switch (obj) {
      case ReminderStatus.pending:
        writer.writeByte(0);
        break;
      case ReminderStatus.completed:
        writer.writeByte(1);
        break;
      case ReminderStatus.missed:
        writer.writeByte(2);
        break;
      case ReminderStatus.archived:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
