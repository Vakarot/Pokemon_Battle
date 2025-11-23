import 'package:latlong2/latlong.dart';
import 'pokemon_model.dart';

class WildPokemon {
  final String id;
  final Pokemon pokemon;
  final LatLng location;
  final DateTime spawnTime;
  final int level;
  bool isCaptured;
  bool isDefeated;

  WildPokemon({
    required this.id,
    required this.pokemon,
    required this.location,
    required this.spawnTime,
    this.level = 1,
    this.isCaptured = false,
    this.isDefeated = false,
  });

  //mengecek apakah wild pokemon masih aktif
  bool get isActive {
    if (isCaptured || isDefeated) return false;
    final now = DateTime.now();
    final difference = now.difference(spawnTime);
    return difference.inMinutes < 30;
  }

  // Waktu yang tersisa hingga despawn
  Duration get timeRemaining {
    final now = DateTime.now();
    final expiryTime = spawnTime.add(Duration(minutes: 30));
    return expiryTime.difference(now);
  }

  // menentukan rarity berdasarkan ID Pokemon
  PokemonRarity get rarity {
    if (pokemon.id > 100 && pokemon.id <= 151) {
      return PokemonRarity.legendary;
    } else if (pokemon.id > 50 && pokemon.id <= 100) {
      return PokemonRarity.rare;
    } else {
      return PokemonRarity.common;
    }
  }

  // defeated
  void defeat() {
    isDefeated = true;
  }

  // captured
  void capture() {
    isCaptured = true;
  }
}

enum PokemonRarity { common, rare, legendary }

extension PokemonRarityExtension on PokemonRarity {
  String get displayName {
    switch (this) {
      case PokemonRarity.common:
        return 'Common';
      case PokemonRarity.rare:
        return 'Rare';
      case PokemonRarity.legendary:
        return 'Legendary';
    }
  }

  double get spawnChance {
    switch (this) {
      case PokemonRarity.common:
        return 0.70; // 70%
      case PokemonRarity.rare:
        return 0.25; // 25%
      case PokemonRarity.legendary:
        return 0.05; // 5%
    }
  }
}
