// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'maintenance_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MaintenanceModelAdapter extends TypeAdapter<MaintenanceModel> {
  @override
  final int typeId = 4;

  @override
  MaintenanceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MaintenanceModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      isFixed: fields[3] as bool,
      reportedDate: fields[4] as DateTime,
      fixedDate: fields[5] as DateTime?,
      reportedBy: fields[6] as String,
      fixedBy: fields[7] as String?,
      priority: fields[8] as MaintenancePriority,
      notes: fields[9] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, MaintenanceModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.isFixed)
      ..writeByte(4)
      ..write(obj.reportedDate)
      ..writeByte(5)
      ..write(obj.fixedDate)
      ..writeByte(6)
      ..write(obj.reportedBy)
      ..writeByte(7)
      ..write(obj.fixedBy)
      ..writeByte(8)
      ..write(obj.priority)
      ..writeByte(9)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaintenanceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class MaintenancePriorityAdapter extends TypeAdapter<MaintenancePriority> {
  @override
  final int typeId = 5;

  @override
  MaintenancePriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return MaintenancePriority.low;
      case 1:
        return MaintenancePriority.medium;
      case 2:
        return MaintenancePriority.high;
      case 3:
        return MaintenancePriority.urgent;
      default:
        return MaintenancePriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, MaintenancePriority obj) {
    switch (obj) {
      case MaintenancePriority.low:
        writer.writeByte(0);
        break;
      case MaintenancePriority.medium:
        writer.writeByte(1);
        break;
      case MaintenancePriority.high:
        writer.writeByte(2);
        break;
      case MaintenancePriority.urgent:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MaintenancePriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
