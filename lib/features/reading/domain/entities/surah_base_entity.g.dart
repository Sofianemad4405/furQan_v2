// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'surah_base_entity.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SurahBaseEntityAdapter extends TypeAdapter<SurahBaseEntity> {
  @override
  final int typeId = 0;

  @override
  SurahBaseEntity read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SurahBaseEntity(
      surahName: fields[0] as String,
      surahNameArabic: fields[1] as String,
      surahNameArabicLong: fields[2] as String,
      surahNameTranslation: fields[3] as String,
      revelationPlace: fields[4] as String,
      totalAyah: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, SurahBaseEntity obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.surahName)
      ..writeByte(1)
      ..write(obj.surahNameArabic)
      ..writeByte(2)
      ..write(obj.surahNameArabicLong)
      ..writeByte(3)
      ..write(obj.surahNameTranslation)
      ..writeByte(4)
      ..write(obj.revelationPlace)
      ..writeByte(5)
      ..write(obj.totalAyah);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SurahBaseEntityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
