// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reminder_category.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReminderCategoryAdapter extends TypeAdapter<ReminderCategory> {
  @override
  final int typeId = 1;

  @override
  ReminderCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ReminderCategory.personal;
      case 1:
        return ReminderCategory.fitness;
      case 2:
        return ReminderCategory.coding;
      case 3:
        return ReminderCategory.study;
      case 4:
        return ReminderCategory.work;
      case 5:
        return ReminderCategory.health;
      case 6:
        return ReminderCategory.finance;
      case 7:
        return ReminderCategory.shopping;
      case 8:
        return ReminderCategory.travel;
      case 9:
        return ReminderCategory.family;
      case 10:
        return ReminderCategory.entertainment;
      case 11:
        return ReminderCategory.custom;
      default:
        return ReminderCategory.personal;
    }
  }

  @override
  void write(BinaryWriter writer, ReminderCategory obj) {
    switch (obj) {
      case ReminderCategory.personal:
        writer.writeByte(0);
        break;
      case ReminderCategory.fitness:
        writer.writeByte(1);
        break;
      case ReminderCategory.coding:
        writer.writeByte(2);
        break;
      case ReminderCategory.study:
        writer.writeByte(3);
        break;
      case ReminderCategory.work:
        writer.writeByte(4);
        break;
      case ReminderCategory.health:
        writer.writeByte(5);
        break;
      case ReminderCategory.finance:
        writer.writeByte(6);
        break;
      case ReminderCategory.shopping:
        writer.writeByte(7);
        break;
      case ReminderCategory.travel:
        writer.writeByte(8);
        break;
      case ReminderCategory.family:
        writer.writeByte(9);
        break;
      case ReminderCategory.entertainment:
        writer.writeByte(10);
        break;
      case ReminderCategory.custom:
        writer.writeByte(11);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReminderCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
