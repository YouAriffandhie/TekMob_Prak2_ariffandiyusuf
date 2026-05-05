// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'game_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class GameAdapter extends TypeAdapter<Game> {
  @override
  final int typeId = 0;

  @override
  Game read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Game(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String,
      longDescription: fields[3] as String,
      price: fields[4] as String,
      rating: fields[5] as double,
      imageColorValue: fields[6] as int,
      category: fields[7] as String,
      developer: fields[8] as String,
      publisher: fields[9] as String,
      releaseDate: fields[10] as String,
      screenshots: (fields[11] as List).cast<String>(),
      systemRequirements: (fields[12] as Map).cast<String, String>(),
      imagePath: fields[13] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, Game obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.longDescription)
      ..writeByte(4)
      ..write(obj.price)
      ..writeByte(5)
      ..write(obj.rating)
      ..writeByte(6)
      ..write(obj.imageColorValue)
      ..writeByte(7)
      ..write(obj.category)
      ..writeByte(8)
      ..write(obj.developer)
      ..writeByte(9)
      ..write(obj.publisher)
      ..writeByte(10)
      ..write(obj.releaseDate)
      ..writeByte(11)
      ..write(obj.screenshots)
      ..writeByte(12)
      ..write(obj.systemRequirements)
      ..writeByte(13)
      ..write(obj.imagePath);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GameAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
