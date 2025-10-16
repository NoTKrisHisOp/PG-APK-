// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chore_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChoreModelAdapter extends TypeAdapter<ChoreModel> {
  @override
  final int typeId = 2;

  @override
  ChoreModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChoreModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      isCompleted: fields[3] as bool,
      createdAt: fields[4] as DateTime,
      completedAt: fields[5] as DateTime?,
      assignedTo: fields[6] as String,
      frequency: fields[7] as ChoreFrequency,
    );
  }

  @override
  void write(BinaryWriter writer, ChoreModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.completedAt)
      ..writeByte(6)
      ..write(obj.assignedTo)
      ..writeByte(7)
      ..write(obj.frequency);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChoreModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class ChoreFrequencyAdapter extends TypeAdapter<ChoreFrequency> {
  @override
  final int typeId = 3;

  @override
  ChoreFrequency read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return ChoreFrequency.daily;
      case 1:
        return ChoreFrequency.weekly;
      case 2:
        return ChoreFrequency.monthly;
      default:
        return ChoreFrequency.daily;
    }
  }

  @override
  void write(BinaryWriter writer, ChoreFrequency obj) {
    switch (obj) {
      case ChoreFrequency.daily:
        writer.writeByte(0);
        break;
      case ChoreFrequency.weekly:
        writer.writeByte(1);
        break;
      case ChoreFrequency.monthly:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChoreFrequencyAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
