// GENERATED CODE - DO NOT MODIFY BY HAND
// (Fields 6-8 were added by hand; older boxes without them still read fine.)

part of 'receipt_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReceiptEntityAdapter extends TypeAdapter<ReceiptEntity> {
  @override
  final int typeId = 1;

  @override
  ReceiptEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReceiptEntity(
      sId: fields[0] as String,
      amount: fields[1] as int,
      status: fields[3] as String,
      date: fields[2] as String,
      img: fields[4] as String,
      userId: fields[5] as String,
      shopName: fields[6] as String? ?? '',
      type: fields[7] as String? ?? '',
      time: fields[8] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, ReceiptEntity obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.sId)
      ..writeByte(1)
      ..write(obj.amount)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.img)
      ..writeByte(5)
      ..write(obj.userId)
      ..writeByte(6)
      ..write(obj.shopName)
      ..writeByte(7)
      ..write(obj.type)
      ..writeByte(8)
      ..write(obj.time);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReceiptEntityAdapter && runtimeType == other.runtimeType && typeId == other.typeId;
}
