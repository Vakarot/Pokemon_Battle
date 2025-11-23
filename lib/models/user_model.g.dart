// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserAdapter extends TypeAdapter<User> {
  @override
  final int typeId = 1;

  @override
  User read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return User(
      username: fields[0] as String,
      password: fields[1] as String,
      wins: fields[2] as int,
      losses: fields[3] as int,
      totalBattles: fields[4] as int,
      createdAt: fields[5] as DateTime?,
      favoritesPokemonIds: (fields[6] as List?)?.cast<int>(),
      profilePicturePath: fields[7] as String?,
      lastGachaTime: fields[8] as DateTime?,
      collectedPokemonIds: (fields[9] as List?)?.cast<int>(),
      pokeCoins: fields[10] as int,
      region: fields[11] as String,
      unlockedPokemonIds: (fields[12] as List?)?.cast<int>(),
    );
  }

  @override
  void write(BinaryWriter writer, User obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.username)
      ..writeByte(1)
      ..write(obj.password)
      ..writeByte(2)
      ..write(obj.wins)
      ..writeByte(3)
      ..write(obj.losses)
      ..writeByte(4)
      ..write(obj.totalBattles)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.favoritesPokemonIds)
      ..writeByte(7)
      ..write(obj.profilePicturePath)
      ..writeByte(8)
      ..write(obj.lastGachaTime)
      ..writeByte(9)
      ..write(obj.collectedPokemonIds)
      ..writeByte(10)
      ..write(obj.pokeCoins)
      ..writeByte(11)
      ..write(obj.region)
      ..writeByte(12)
      ..write(obj.unlockedPokemonIds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
