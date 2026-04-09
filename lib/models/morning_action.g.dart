// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'morning_action.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class MorningActionAdapter extends TypeAdapter<MorningAction> {
  @override
  final int typeId = 0;

  @override
  MorningAction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return MorningAction(
      name: fields[0] as String,
      durationInMinutes: fields[1] as int,
      isEnabled: fields[2] as bool,
      iconDataMap: (fields[3] as Map?)?.cast<String, dynamic>(),
    );
  }

  @override
  void write(BinaryWriter writer, MorningAction obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.name)
      ..writeByte(1)
      ..write(obj.durationInMinutes)
      ..writeByte(2)
      ..write(obj.isEnabled)
      ..writeByte(3)
      ..write(obj.iconDataMap);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MorningActionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
