import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 1)
class User extends HiveObject {
  @HiveField(0)
  final String username;

  @HiveField(1)
  final String password;

  @HiveField(2)
  int wins;

  @HiveField(3)
  int losses;

  @HiveField(4)
  int totalBattles;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  List<int> favoritesPokemonIds;

  @HiveField(7)
  String? profilePicturePath;

  @HiveField(8)
  DateTime? lastGachaTime;

  @HiveField(9)
  List<int> collectedPokemonIds;

  @HiveField(10)
  int pokeCoins;

  @HiveField(11)
  String region;

  @HiveField(12)
  List<int> unlockedPokemonIds;

  User({
    required this.username,
    required this.password,
    this.wins = 0,
    this.losses = 0,
    this.totalBattles = 0,
    DateTime? createdAt,
    List<int>? favoritesPokemonIds,
    this.profilePicturePath,
    this.lastGachaTime,
    List<int>? collectedPokemonIds,
    this.pokeCoins = 0,
    this.region = 'kanto',
    List<int>? unlockedPokemonIds,
  }) : createdAt = createdAt ?? DateTime.now(),
       favoritesPokemonIds = favoritesPokemonIds ?? [],
       collectedPokemonIds = collectedPokemonIds ?? [],
       unlockedPokemonIds = unlockedPokemonIds ?? [];

  void addWin() {
    wins++;
    totalBattles++;
    save();
  }

  void addLoss() {
    losses++;
    totalBattles++;
    save();
  }

  double get winRate {
    if (totalBattles == 0) return 0.0;
    return (wins / totalBattles) * 100;
  }

  // Gacha cooldown methods
  bool canDoGacha() {
    if (lastGachaTime == null) return true;
    final now = DateTime.now();
    final difference = now.difference(lastGachaTime!);
    return difference.inHours >= 24;
  }

  Duration getRemainingGachaCooldown() {
    if (lastGachaTime == null) return Duration.zero;
    final now = DateTime.now();
    final nextGacha = lastGachaTime!.add(Duration(hours: 24));
    final remaining = nextGacha.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  void updateLastGachaTime() {
    lastGachaTime = DateTime.now();
    save();
  }

  // Reset gacha cooldown
  void resetGachaCooldown() {
    lastGachaTime = null;
    save();
  }

  void addCollectedPokemon(int pokemonId) {
    if (!collectedPokemonIds.contains(pokemonId)) {
      collectedPokemonIds.add(pokemonId);
      save();
    }
  }

  bool hasPokemon(int pokemonId) {
    return collectedPokemonIds.contains(pokemonId);
  }

  // Pokemon unlock methods
  void unlockPokemon(int pokemonId) {
    if (!unlockedPokemonIds.contains(pokemonId)) {
      unlockedPokemonIds.add(pokemonId);
      save();
    }
  }

  bool isPokemonUnlocked(int pokemonId) {
    return unlockedPokemonIds.contains(pokemonId);
  }

  // PokéCoin methods
  void addPokeCoins(int amount) {
    pokeCoins += amount;
    save();
  }

  void spendPokeCoins(int amount) {
    if (pokeCoins >= amount) {
      pokeCoins -= amount;
      save();
    }
  }

  bool canAfford(int amount) {
    return pokeCoins >= amount;
  }

  // Region methods
  void updateRegion(String newRegion) {
    region = newRegion;
    save();
  }
}
