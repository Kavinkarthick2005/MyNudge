// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_repeat.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderRepeatAdapter extends TypeAdapter<ReminderRepeat> {
  @override
  final int typeId = 3;

  @override
  ReminderRepeat read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderRepeat.none;
      case 1:
        return ReminderRepeat.daily;
      case 2:
        return ReminderRepeat.weekdays;
      case 3:
        return ReminderRepeat.weekends;
      case 4:
        return ReminderRepeat.weekly;
      case 5:
        return ReminderRepeat.monthly;
      case 6:
        return ReminderRepeat.yearly;
      case 7:
        return ReminderRepeat.custom;
      default:
        return ReminderRepeat.none;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderRepeat obj) {
    switch (obj) {
      case ReminderRepeat.none:
        writer.writeByte(0);
        break;
      case ReminderRepeat.daily:
        writer.writeByte(1);
        break;
      case ReminderRepeat.weekdays:
        writer.writeByte(2);
        break;
      case ReminderRepeat.weekends:
        writer.writeByte(3);
        break;
      case ReminderRepeat.weekly:
        writer.writeByte(4);
        break;
      case ReminderRepeat.monthly:
        writer.writeByte(5);
        break;
      case ReminderRepeat.yearly:
        writer.writeByte(6);
        break;
      case ReminderRepeat.custom:
        writer.writeByte(7);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderRepeatAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
