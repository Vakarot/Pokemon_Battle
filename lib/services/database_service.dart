import 'package:hive_flutter/hive_flutter.dart';
import '../models/pokemon_model.dart';
import '../models/user_model.dart';
import '../models/journal_entry_model.dart';
import 'pokeapi_service.dart';
import 'dart:math';

class DatabaseService {
  static const String userBoxName = 'users';
  static const String pokemonBoxName = 'pokemon_cache';
  static const String settingsBoxName = 'settings';
  static const String journalBoxName = 'journal_entries';

  static Box<User>? _userBox;
  static Box<Pokemon>? _pokemonBox;
  static Box<JournalEntry>? _journalBox;
  static Box? _settingsBox;

  // Inisialisasi database dan membuka box
  static Future<void> init() async {
    await Hive.initFlutter();

    // mendaftarkan adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(PokemonAdapter());
      print('✅ PokemonAdapter registered (typeId: 0)');
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UserAdapter());
      print('✅ UserAdapter registered (typeId: 1)');
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(JournalEntryAdapter());
      print('✅ JournalEntryAdapter registered (typeId: 2)');
    }

    // Buka box
    _userBox = await Hive.openBox<User>(userBoxName);
    _pokemonBox = await Hive.openBox<Pokemon>(pokemonBoxName);
    _journalBox = await Hive.openBox<JournalEntry>(journalBoxName);
    _settingsBox = await Hive.openBox(settingsBoxName);

    print('✅ All boxes opened successfully');

    await _migrateUsers();

    await _initializePokemonCache();
  }

  // migrasi data user lama ke format baru
  static Future<void> _migrateUsers() async {
    try {
      if (_userBox!.isEmpty) {
        print('No users to migrate');
        return;
      }

      print('Starting user migration...');
      int migratedCount = 0;

      for (var user in _userBox!.values) {
        bool needsSave = false;

        // Beri starter PokéCoins jika belum punya
        if (user.pokeCoins == 0 && user.totalBattles > 0) {
          user.pokeCoins = 100;
          needsSave = true;
          print('Migrated ${user.username}: Added 100 starter PokéCoins');
        }

        // mengatur region default jika kosong
        if (user.region.isEmpty) {
          user.region = 'kanto';
          needsSave = true;
          print('Migrated ${user.username}: Set default region to Kanto');
        }

        // Berikan 3 Pokemon starter jika belum punya
        if (user.unlockedPokemonIds.isEmpty && user.totalBattles == 0) {
          final starterIds = _getRandomStarters();
          user.unlockedPokemonIds.addAll(starterIds);
          needsSave = true;
          print('Migrated ${user.username}: Added starter Pokemon $starterIds');
        }

        if (needsSave) {
          await user.save();
          migratedCount++;
        }
      }

      if (migratedCount > 0) {
        print('Migration complete: $migratedCount users migrated');
      } else {
        print('All users already up to date');
      }
    } catch (e) {
      print('Error during user migration: $e');
    }
  }

  static List<int> _getRandomStarters() {
    final random = Random();
    final starters = <int>[];
    final commonIds = List.generate(50, (i) => i + 1); // ID 1-50

    while (starters.length < 3) {
      final id = commonIds[random.nextInt(commonIds.length)];
      if (!starters.contains(id)) {
        starters.add(id);
      }
    }

    return starters;
  }

  // Inisialisasi cache Pokemon
  static Future<void> _initializePokemonCache() async {
    if (_pokemonBox!.isEmpty) {
      print('Initializing Pokemon cache...');
      final apiService = PokeApiService();

      // ambil 20 Pokemon pertama sebagai cache awal
      final pokemonList = await apiService.fetchGen1Pokemon(start: 1, end: 20);

      for (var pokemon in pokemonList) {
        await _pokemonBox!.put(pokemon.id, pokemon);
      }

      await _settingsBox!.put('pokemon_cache_initialized', true);
      print('Pokemon cache initialized with ${pokemonList.length} Pokemon');
    }
  }

  // memuat lebih banyak Pokemon ke cache
  static Future<void> fetchMorePokemon(int start, int end) async {
    final apiService = PokeApiService();
    final pokemonList = await apiService.fetchGen1Pokemon(
      start: start,
      end: end,
    );

    for (var pokemon in pokemonList) {
      await _pokemonBox!.put(pokemon.id, pokemon);
    }
  }

  // User operations
  static Future<User?> getUser(String username) async {
    return _userBox!.get(username);
  }

  static Future<void> saveUser(User user) async {
    await _userBox!.put(user.username, user);
  }

  static Future<User?> loginUser(String username, String password) async {
    final user = await getUser(username);
    if (user != null && user.password == password) {
      return user;
    }
    return null;
  }

  static Future<bool> registerUser(String username, String password) async {
    final existingUser = await getUser(username);
    if (existingUser != null) {
      return false;
    }

    // Buat user baru dengan 3 Pokemon starter
    final starterIds = _getRandomStarters();
    final newUser = User(
      username: username,
      password: password,
      unlockedPokemonIds: starterIds,
    );
    await saveUser(newUser);

    print('✅ New user registered with starter Pokemon: $starterIds');
    return true;
  }

  static List<User> getAllUsers() {
    return _userBox!.values.toList();
  }

  // Pokemon operations
  static Pokemon? getPokemon(int id) {
    return _pokemonBox!.get(id);
  }

  static List<Pokemon> getAllPokemon() {
    return _pokemonBox!.values.toList();
  }

  static List<Pokemon> getPlayablePokemon() {
    // mengambil 20 Pokemon pertama sebagai Pokemon yang dapat dimainkan
    final allPokemon = getAllPokemon();
    return allPokemon.take(20).toList();
  }

  static List<Pokemon> getEnemyPokemon() {
    // Mengembalikan pilihan acak dari Pokemon yang di-cache
    final allPokemon = getAllPokemon();
    if (allPokemon.length > 20) {
      return allPokemon.skip(20).take(20).toList();
    }
    return allPokemon;
  }

  static Future<void> savePokemon(Pokemon pokemon) async {
    await _pokemonBox!.put(pokemon.id, pokemon);
  }

  static int getPokemonCount() {
    return _pokemonBox!.length;
  }

  // Journal operations
  static Future<void> saveJournalEntry(JournalEntry entry) async {
    await _journalBox!.put(entry.id, entry);
    print('✅ Journal entry saved: ${entry.id}');
  }

  static Future<void> deleteJournalEntry(String id) async {
    await _journalBox!.delete(id);
    print('✅ Journal entry deleted: $id');
  }

  static JournalEntry? getJournalEntry(String id) {
    return _journalBox!.get(id);
  }

  static List<JournalEntry> getAllJournalEntries() {
    return _journalBox!.values.toList();
  }

  static List<JournalEntry> getJournalEntriesByUser(String username) {
    return _journalBox!.values
        .where((entry) => entry.username == username)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static List<JournalEntry> getJournalEntriesByCategory(
    String username,
    String category,
  ) {
    return _journalBox!.values
        .where(
          (entry) => entry.username == username && entry.category == category,
        )
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static int getJournalEntryCount({String? username}) {
    if (username != null) {
      return _journalBox!.values
          .where((entry) => entry.username == username)
          .length;
    }
    return _journalBox!.length;
  }

  // Settings operations
  static Future<void> setSetting(String key, dynamic value) async {
    await _settingsBox!.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox!.get(key, defaultValue: defaultValue);
  }

  // menghapus semua data (untuk pengujian)
  static Future<void> clearAllData() async {
    await _userBox!.clear();
    await _pokemonBox!.clear();
    await _journalBox!.clear();
    await _settingsBox!.clear();
  }

  // menutup box saat aplikasi ditutup
  static Future<void> close() async {
    await _userBox?.close();
    await _pokemonBox?.close();
    await _journalBox?.close();
    await _settingsBox?.close();
  }

  // memberikan bonus selamat datang kepada semua user
  static Future<void> giveWelcomeBonus(int amount) async {
    try {
      for (var user in _userBox!.values) {
        user.addPokeCoins(amount);
      }
      print(
        'Welcome bonus of $amount PokéCoins given to ${_userBox!.length} users',
      );
    } catch (e) {
      print('Error giving welcome bonus: $e');
    }
  }
}
