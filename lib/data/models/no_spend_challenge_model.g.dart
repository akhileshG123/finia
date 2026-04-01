// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'no_spend_challenge_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class NoSpendChallengeModelAdapter extends TypeAdapter<NoSpendChallengeModel> {
  @override
  final int typeId = 2;

  @override
  NoSpendChallengeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NoSpendChallengeModel(
      startDate: fields[0] as DateTime,
      durationDays: fields[1] as int,
      spendDays: (fields[2] as List).cast<DateTime>(),
      isActive: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, NoSpendChallengeModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.startDate)
      ..writeByte(1)
      ..write(obj.durationDays)
      ..writeByte(2)
      ..write(obj.spendDays)
      ..writeByte(3)
      ..write(obj.isActive);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoSpendChallengeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
