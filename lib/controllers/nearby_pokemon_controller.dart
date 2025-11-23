import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'dart:math';
import '../models/wild_pokemon_model.dart';
import '../models/pokemon_model.dart';
import '../services/location_service.dart';

class NearbyPokemonController extends ChangeNotifier {
  final LocationService _locationService = LocationService();

  List<WildPokemon> _wildPokemon = [];
  LatLng? _playerLocation;
  bool _isScanning = false;
  bool _hasSpawned = false; // mencegah spawn ulang
  String? _errorMessage;

  List<WildPokemon> get wildPokemon =>
      _wildPokemon.where((wp) => wp.isActive).toList();
  LatLng? get playerLocation => _playerLocation;
  bool get isScanning => _isScanning;
  String? get errorMessage => _errorMessage;
  bool get hasSpawned => _hasSpawned;

  // Inisialisasi - hanya spawn sekali per sesi
  Future<void> initialize(List<Pokemon> availablePokemon) async {
    if (_hasSpawned) {
      await updatePlayerLocation();
      return;
    }

    await spawnPokemonNearby(availablePokemon);
  }

  // spawn Pokemon di sekitar lokasi pemain
  Future<void> spawnPokemonNearby(
    List<Pokemon> availablePokemon, {
    int count = 10,
  }) async {
    _isScanning = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final position = await _locationService.getCurrentLocation();
      if (position == null) {
        _errorMessage =
            'Unable to get your location. Please check:\n'
            '• Location services enabled\n'
            '• App has location permission\n'
            '• GPS signal available';
        _isScanning = false;
        notifyListeners();
        return;
      }

      _playerLocation = LatLng(position.latitude, position.longitude);

      print(
        '📍 Player location: ${_playerLocation!.latitude}, ${_playerLocation!.longitude}',
      );

      _wildPokemon.clear();

      // menghasilkan titik spawn acak
      final spawnLocations = _locationService.generateMultiplePoints(
        _playerLocation!,
        count,
        500,
        5000,
      );

      // membuat wild Pokemon
      final random = Random();
      for (int i = 0; i < spawnLocations.length; i++) {
        // Tentukan rarity
        final rarityRoll = random.nextDouble();
        Pokemon? selectedPokemon;

        if (rarityRoll < 0.05) {
          // 5% Legendary (ID 101-151)
          final legendaries =
              availablePokemon.where((p) => p.id > 100 && p.id <= 151).toList();
          if (legendaries.isNotEmpty) {
            selectedPokemon = legendaries[random.nextInt(legendaries.length)];
          }
        } else if (rarityRoll < 0.30) {
          // 25% Rare (ID 51-100)
          final rares =
              availablePokemon.where((p) => p.id > 50 && p.id <= 100).toList();
          if (rares.isNotEmpty) {
            selectedPokemon = rares[random.nextInt(rares.length)];
          }
        }

        // 70% common
        if (selectedPokemon == null) {
          final commons =
              availablePokemon.where((p) => p.id >= 1 && p.id <= 50).toList();
          selectedPokemon =
              commons.isNotEmpty
                  ? commons[random.nextInt(commons.length)]
                  : availablePokemon[random.nextInt(availablePokemon.length)];
        }

        final wildPokemon = WildPokemon(
          id: '${DateTime.now().millisecondsSinceEpoch}_$i',
          pokemon: selectedPokemon,
          location: spawnLocations[i],
          spawnTime: DateTime.now(),
          level: 1 + random.nextInt(10),
        );

        _wildPokemon.add(wildPokemon);
      }

      _hasSpawned = true;
      _isScanning = false;
      notifyListeners();

      print('✅ Spawned ${_wildPokemon.length} Pokemon');
    } catch (e) {
      _errorMessage = 'Error spawning Pokemon: $e';
      _isScanning = false;
      notifyListeners();
      print('❌ Error: $e');
    }
  }

  // Manual refresh - clear and respawn
  Future<void> refreshSpawns(List<Pokemon> availablePokemon) async {
    _hasSpawned = false;
    _wildPokemon.clear();
    await spawnPokemonNearby(availablePokemon);
  }

  // menghitung jarak ke wild Pokemon
  double getDistanceTo(WildPokemon wildPokemon) {
    if (_playerLocation == null) return double.infinity;
    return _locationService.calculateDistance(
      _playerLocation!,
      wildPokemon.location,
    );
  }

  String getFormattedDistance(WildPokemon wildPokemon) {
    final distance = getDistanceTo(wildPokemon);
    return _locationService.formatDistance(distance);
  }

  // mengecek apakah dalam jarak battle
  bool isInBattleRange(WildPokemon wildPokemon) {
    if (_playerLocation == null) return false;
    return _locationService.isWithinRange(
      _playerLocation!,
      wildPokemon.location,
      500,
    );
  }

  List<WildPokemon> getNearbyPokemonSorted() {
    if (_playerLocation == null) return [];

    final active = wildPokemon;
    active.sort((a, b) {
      final distA = getDistanceTo(a);
      final distB = getDistanceTo(b);
      return distA.compareTo(distB);
    });

    return active;
  }

  // memperbarui lokasi pemain
  Future<void> updatePlayerLocation() async {
    final position = await _locationService.getCurrentLocation();
    if (position != null) {
      _playerLocation = LatLng(position.latitude, position.longitude);
      print(
        '📍 Location updated: ${_playerLocation!.latitude}, ${_playerLocation!.longitude}',
      );
      notifyListeners();
    }
  }

  // Tandai Pokemon jika telah dikalahkan
  void defeatPokemon(String wildPokemonId) {
    final index = _wildPokemon.indexWhere((wp) => wp.id == wildPokemonId);
    if (index != -1) {
      _wildPokemon[index].defeat();
      notifyListeners();
    }
  }

  // membersihkan spawn yang telah kedaluwarsa
  void cleanupExpiredSpawns() {
    final before = _wildPokemon.length;
    _wildPokemon.removeWhere((wp) => !wp.isActive);
    if (_wildPokemon.length != before) {
      print('🧹 Cleaned up ${before - _wildPokemon.length} expired spawns');
      notifyListeners();
    }
  }

  void clearAllSpawns() {
    _wildPokemon.clear();
    _hasSpawned = false;
    _playerLocation = null;
    notifyListeners();
  }

  WildPokemon? getWildPokemonById(String id) {
    try {
      return _wildPokemon.firstWhere((wp) => wp.id == id);
    } catch (e) {
      return null;
    }
  }
}
