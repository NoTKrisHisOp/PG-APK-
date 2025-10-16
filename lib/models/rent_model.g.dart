// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rent_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RentModelAdapter extends TypeAdapter<RentModel> {
  @override
  final int typeId = 0;

  @override
  RentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RentModel(
      id: fields[0] as String,
      amount: fields[1] as double,
      isPaid: fields[2] as bool,
      paymentDate: fields[3] as DateTime,
      monthYear: fields[4] as DateTime,
      notes: fields[5] as String?,
      paidBy: fields[6] as String?,
      roommates: (fields[7] as List?)?.cast<String>(),
      roommatePayments: (fields[8] as Map?)?.cast<String, bool>(),
      roommateActualPayments: (fields[9] as Map?)?.cast<String, double>(),
    );
  }

  @override
  void write(BinaryWriter writer, RentModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.isPaid)
      ..writeByte(3)
      ..write(obj.paymentDate)
      ..writeByte(4)
      ..write(obj.monthYear)
      ..writeByte(5)
      ..write(obj.notes)
      ..writeByte(6)
      ..write(obj.paidBy)
      ..writeByte(7)
      ..write(obj.roommates)
      ..writeByte(8)
      ..write(obj.roommatePayments)
      ..writeByte(9)
      ..write(obj.roommateActualPayments);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
