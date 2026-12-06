// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'court.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CourtAdapter extends TypeAdapter<Court> {
  @override
  final int typeId = 1;

  @override
  Court read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Court(
      id: fields[0] as String,
      name: fields[1] as String,
      pricePerHour: fields[2] as double,
      location: fields[3] as String,
      district: fields[9] as String,
      address: fields[10] as String,
      description: fields[4] as String?,
      imageUrl: fields[5] as String?,
      isVip: fields[6] as bool,
      rating: fields[7] as double,
      operatingHours: fields[8] as String?,
      amenities: (fields[11] as List).cast<String>(),
      courtType: fields[12] as String,
      distance: fields[13] as double,
      totalReviews: fields[14] as int,
      phoneNumber: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Court obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.pricePerHour)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.description)
      ..writeByte(5)
      ..write(obj.imageUrl)
      ..writeByte(6)
      ..write(obj.isVip)
      ..writeByte(7)
      ..write(obj.rating)
      ..writeByte(8)
      ..write(obj.operatingHours)
      ..writeByte(9)
      ..write(obj.district)
      ..writeByte(10)
      ..write(obj.address)
      ..writeByte(11)
      ..write(obj.amenities)
      ..writeByte(12)
      ..write(obj.courtType)
      ..writeByte(13)
      ..write(obj.distance)
      ..writeByte(14)
      ..write(obj.totalReviews)
      ..writeByte(15)
      ..write(obj.phoneNumber);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CourtAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
