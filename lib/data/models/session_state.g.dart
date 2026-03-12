// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_state.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SessionStateModelAdapter extends TypeAdapter<SessionStateModel> {
  @override
  final int typeId = 1;

  @override
  SessionStateModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SessionStateModel(
      activeAmbienceId: fields[0] as String,
      remainingSeconds: fields[1] as int,
      isPlaying: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SessionStateModel obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.activeAmbienceId)
      ..writeByte(1)
      ..write(obj.remainingSeconds)
      ..writeByte(2)
      ..write(obj.isPlaying);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionStateModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
