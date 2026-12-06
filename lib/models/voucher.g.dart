// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voucher.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class VoucherAdapter extends TypeAdapter<Voucher> {
  @override
  final int typeId = 4;

  @override
  Voucher read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Voucher(
      id: fields[0] as String,
      code: fields[1] as String,
      title: fields[2] as String,
      description: fields[3] as String,
      type: fields[4] as VoucherType,
      value: fields[5] as double,
      minPurchase: fields[6] as double,
      maxDiscount: fields[7] as double?,
      validFrom: fields[8] as DateTime,
      validUntil: fields[9] as DateTime,
      usageLimit: fields[10] as int,
      usedCount: fields[11] as int,
      isActive: fields[12] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, Voucher obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.code)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.description)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.value)
      ..writeByte(6)
      ..write(obj.minPurchase)
      ..writeByte(7)
      ..write(obj.maxDiscount)
      ..writeByte(8)
      ..write(obj.validFrom)
      ..writeByte(9)
      ..write(obj.validUntil)
      ..writeByte(10)
      ..write(obj.usageLimit)
      ..writeByte(11)
      ..write(obj.usedCount)
      ..writeByte(12)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VoucherAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class VoucherTypeAdapter extends TypeAdapter<VoucherType> {
  @override
  final int typeId = 5;

  @override
  VoucherType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return VoucherType.percent;
      case 1:
        return VoucherType.fixed;
      default:
        return VoucherType.percent;
    }
  }

  @override
  void write(BinaryWriter writer, VoucherType obj) {
    switch (obj) {
      case VoucherType.percent:
        writer.writeByte(0);
        break;
      case VoucherType.fixed:
        writer.writeByte(1);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VoucherTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
