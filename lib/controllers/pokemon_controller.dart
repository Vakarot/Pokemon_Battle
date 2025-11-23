import 'package:flutter/foundation.dart';
import '../models/pokemon_model.dart';
import '../services/database_service.dart';
import '../services/pokeapi_service.dart';
import 'dart:math';

class PokemonController extends ChangeNotifier {
  final PokeApiService _apiService = PokeApiService();

  List<Pokemon> _allPokemon = [];
  List<Pokemon> _playablePokemon = [];
  List<Pokemon> _enemyPokemon = [];

  bool _isLoading = false;
  bool _isFetchingMore = false;
  String? _errorMessage;
  int _cacheProgress = 0;

  List<Pokemon> get allPokemon => _allPokemon;
  List<Pokemon> get playablePokemon => _playablePokemon;
  List<Pokemon> get enemyPokemon => _enemyPokemon;
  bool get isLoading => _isLoading;
  bool get isFetchingMore => _isFetchingMore;
  String? get errorMessage => _errorMessage;
  int get cacheProgress => _cacheProgress;
  int get cachedCount => _allPokemon.length;

  // mengambil daftar Pokemon yang sudah dibuka
  List<Pokemon> getUnlockedPokemon(List<int> unlockedIds) {
    return _allPokemon.where((p) => unlockedIds.contains(p.id)).toList();
  }

  // Inisialisasi controller dan load data awal
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _loadFromCache();

      // jika cache kosong, fetch dari API
      if (_allPokemon.isEmpty) {
        await fetchInitialPokemon();
      } else if (_allPokemon.length < 20) {
        fetchMorePokemonInBackground(21, 50);
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to initialize Pokemon: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // load Pokemon dari cache lokal
  Future<void> _loadFromCache() async {
    _allPokemon = DatabaseService.getAllPokemon();
    _updatePokemonLists();
    notifyListeners();
  }

  // Fetch initial pokemon dari API
  Future<void> fetchInitialPokemon() async {
    _isLoading = true;
    _cacheProgress = 0;
    notifyListeners();

    try {
      // fetch 50 Pokemon pertama
      for (int i = 1; i <= 50; i++) {
        final pokemon = await _apiService.fetchPokemon(i);
        if (pokemon != null) {
          await DatabaseService.savePokemon(pokemon);
          _allPokemon.add(pokemon);
          _cacheProgress = ((i / 50) * 100).toInt();
          notifyListeners();
        }

        // delay kecil untuk menghindari rate limit
        await Future.delayed(const Duration(milliseconds: 100));
      }

      _updatePokemonLists();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch Pokemon: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void fetchMorePokemonInBackground(int start, int end) async {
    if (_isFetchingMore) return;

    _isFetchingMore = true;
    notifyListeners();

    try {
      for (int i = start; i <= end; i++) {
        // Cek jika sudah ada di cache
        if (DatabaseService.getPokemon(i) != null) continue;

        final pokemon = await _apiService.fetchPokemon(i);
        if (pokemon != null) {
          await DatabaseService.savePokemon(pokemon);
          _allPokemon.add(pokemon);
        }

        await Future.delayed(const Duration(milliseconds: 150));
      }

      _updatePokemonLists();
      _isFetchingMore = false;
      notifyListeners();
    } catch (e) {
      print('Background fetch error: $e');
      _isFetchingMore = false;
      notifyListeners();
    }
  }

  // memperbarui daftar Pokemon yang dapat dimainkan dan musuh
  void _updatePokemonLists() {
    // Semua Pokemon yang di-cache dapat digunakan untuk musuh
    _enemyPokemon = List.from(_allPokemon);

    // Daftar yang dapat dimainkan akan difilter berdasarkan ID yang dibuka di UI
    _playablePokemon = List.from(_allPokemon);
  }

  // mengambil musuh acak
  Pokemon getRandomEnemy() {
    if (_enemyPokemon.isEmpty) {
      throw Exception('No enemy Pokemon available');
    }
    final random = Random();
    return _enemyPokemon[random.nextInt(_enemyPokemon.length)];
  }

  // mengambil Pokemon berdasarkan ID
  Pokemon? getPokemonById(int id) {
    try {
      return _allPokemon.firstWhere((p) => p.id == id);
    } catch (e) {
      return DatabaseService.getPokemon(id);
    }
  }

  // menacar Pokemon berdasarkan nama (hanya yang dibuka)
  List<Pokemon> searchPokemon(String query, List<int> unlockedIds) {
    if (query.isEmpty) {
      return _playablePokemon.where((p) => unlockedIds.contains(p.id)).toList();
    }

    return _playablePokemon.where((pokemon) {
      return unlockedIds.contains(pokemon.id) &&
          pokemon.name.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  // menfilter Pokemon berdasarkan tipe (hanya yang dibuka)
  List<Pokemon> filterByType(String type, List<int> unlockedIds) {
    return _playablePokemon.where((pokemon) {
      return unlockedIds.contains(pokemon.id) &&
          pokemon.types.any((t) => t.toLowerCase() == type.toLowerCase());
    }).toList();
  }

  // Refresh Pokemon data
  Future<void> refresh() async {
    await _loadFromCache();
  }

  // Clear error
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // mengambil semua Pokemon generasi 1 dan menyimpannya ke cache
  Future<void> fetchAllGen1Pokemon() async {
    _isLoading = true;
    _cacheProgress = 0;
    notifyListeners();

    try {
      for (int i = 1; i <= 151; i++) {
        // Cek jika sudah ada di cache
        if (DatabaseService.getPokemon(i) != null) {
          _cacheProgress = ((i / 151) * 100).toInt();
          notifyListeners();
          continue;
        }

        final pokemon = await _apiService.fetchPokemon(i);
        if (pokemon != null) {
          await DatabaseService.savePokemon(pokemon);
          if (!_allPokemon.any((p) => p.id == i)) {
            _allPokemon.add(pokemon);
          }
        }

        _cacheProgress = ((i / 151) * 100).toInt();
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 100));
      }

      _updatePokemonLists();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to fetch all Pokemon: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
}
