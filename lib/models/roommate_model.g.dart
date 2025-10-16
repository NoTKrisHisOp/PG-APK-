// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'roommate_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RoommateModelAdapter extends TypeAdapter<RoommateModel> {
  @override
  final int typeId = 7;

  @override
  RoommateModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RoommateModel(
      id: fields[0] as String,
      name: fields[1] as String,
      isActive: fields[2] as bool,
      createdAt: fields[3] as DateTime,
      joinedDate: fields[4] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, RoommateModel obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.isActive)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.joinedDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RoommateModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}





