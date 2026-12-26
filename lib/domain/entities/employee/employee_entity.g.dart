// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EmployeeEntityAdapter extends TypeAdapter<EmployeeEntity> {
  @override
  final int typeId = 2;

  @override
  EmployeeEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EmployeeEntity(
      status: fields[0] as String?,
      total: fields[1] as int?,
      totalAccepted: fields[2] as int?,
      balance: fields[3] as int?,
      employeeName: fields[4] as String?,
      employeeImage: fields[5] as String?,
      rejectStatusNum: fields[8] as int?,
      acceptStatusNum: fields[7] as int?,
      lastReceiptDate: fields[9] as dynamic,
      processingStatusNum: fields[6] as int?,
    );
  }

  @override
  void write(BinaryWriter writer, EmployeeEntity obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.status)
      ..writeByte(1)
      ..write(obj.total)
      ..writeByte(2)
      ..write(obj.totalAccepted)
      ..writeByte(3)
      ..write(obj.balance)
      ..writeByte(4)
      ..write(obj.employeeName)
      ..writeByte(5)
      ..write(obj.employeeImage)
      ..writeByte(6)
      ..write(obj.processingStatusNum)
      ..writeByte(7)
      ..write(obj.acceptStatusNum)
      ..writeByte(8)
      ..write(obj.rejectStatusNum)
      ..writeByte(9)
      ..write(obj.lastReceiptDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmployeeEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
