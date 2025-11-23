import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import '../controllers/nearby_pokemon_controller.dart';
import '../controllers/pokemon_controller.dart';
import '../controllers/auth_controller.dart';
import '../models/wild_pokemon_model.dart';
import '../models/pokemon_model.dart' as pokemon_model;
import '../widgets/battle_game_widget.dart';

class NearbyPokemonScreen extends StatefulWidget {
  const NearbyPokemonScreen({super.key});

  @override
  State<NearbyPokemonScreen> createState() => _NearbyPokemonScreenState();
}

class _NearbyPokemonScreenState extends State<NearbyPokemonScreen> {
  final MapController _mapController = MapController();
  Timer? _cleanupTimer;
  Timer? _locationTimer;

  @override
  void initState() {
    super.initState();
    _initializeNearby();

    // membersihkan spawn Pokemon yang sudah kedaluwarsa setiap menit
    _cleanupTimer = Timer.periodic(Duration(minutes: 1), (timer) {
      context.read<NearbyPokemonController>().cleanupExpiredSpawns();
    });

    // Memperbarui lokasi setiap 10 detik
    _locationTimer = Timer.periodic(Duration(seconds: 10), (timer) {
      context.read<NearbyPokemonController>().updatePlayerLocation();
    });
  }

  @override
  void dispose() {
    _cleanupTimer?.cancel();
    _locationTimer?.cancel();
    super.dispose();
  }

  Future<void> _initializeNearby() async {
    final nearbyController = context.read<NearbyPokemonController>();
    final pokemonController = context.read<PokemonController>();

    await nearbyController.spawnPokemonNearby(
      pokemonController.allPokemon,
      count: 15,
    );

    // Pusatkan peta ke lokasi pemain setelah inisialisasi
    if (nearbyController.playerLocation != null) {
      _mapController.move(nearbyController.playerLocation!, 14.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a0033), Color(0xFF2d1b69), Color(0xFF0f4c5c)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: Consumer<NearbyPokemonController>(
                  builder: (context, controller, _) {
                    if (controller.isScanning) {
                      return _buildLoadingState();
                    }

                    if (controller.errorMessage != null) {
                      return _buildErrorState(controller.errorMessage!);
                    }

                    if (controller.playerLocation == null) {
                      return _buildNoLocationState();
                    }

                    return Stack(
                      children: [
                        _buildMap(controller),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: _buildPokemonList(controller),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _buildFloatingButtons(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1a0033), Color(0xFF2d1b69).withOpacity(0.8)],
        ),
        border: Border(
          bottom: BorderSide(color: Colors.cyan.withOpacity(0.3), width: 2),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.radar, color: Colors.green, size: 28),
                    const SizedBox(width: 8),
                    Text(
                      'NEARBY POKEMON',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Consumer<NearbyPokemonController>(
                  builder: (context, controller, _) {
                    final count = controller.wildPokemon.length;
                    return Text(
                      '$count wild Pokemon detected',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMap(NearbyPokemonController controller) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: controller.playerLocation!,
        initialZoom: 14.0,
        minZoom: 12.0,
        maxZoom: 18.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.proyek_akhir',
        ),
        // Wild Pokemon markers
        MarkerLayer(
          markers:
              controller.wildPokemon.map((wildPokemon) {
                return Marker(
                  point: wildPokemon.location,
                  width: 60,
                  height: 60,
                  child: GestureDetector(
                    onTap: () => _showPokemonDetail(wildPokemon),
                    child: _buildPokemonMarker(wildPokemon, controller),
                  ),
                );
              }).toList(),
        ),
        // Player marker
        MarkerLayer(
          markers: [
            Marker(
              point: controller.playerLocation!,
              width: 50,
              height: 50,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.5),
                      blurRadius: 10,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Icon(Icons.person_pin, color: Colors.white, size: 30),
              ),
            ),
          ],
        ),
        CircleLayer(
          circles: [
            CircleMarker(
              point: controller.playerLocation!,
              radius: 100,
              useRadiusInMeter: true,
              color: Colors.blue.withOpacity(0.1),
              borderColor: Colors.blue.withOpacity(0.3),
              borderStrokeWidth: 2,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPokemonMarker(
    WildPokemon wildPokemon,
    NearbyPokemonController controller,
  ) {
    final isInRange = controller.isInBattleRange(wildPokemon);
    final rarity = wildPokemon.rarity;

    Color markerColor;
    switch (rarity) {
      case PokemonRarity.legendary:
        markerColor = Colors.amber;
        break;
      case PokemonRarity.rare:
        markerColor = Colors.purple;
        break;
      case PokemonRarity.common:
        markerColor = Colors.green;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: markerColor.withOpacity(0.9),
        shape: BoxShape.circle,
        border: Border.all(
          color: isInRange ? Colors.white : markerColor.withOpacity(0.7),
          width: isInRange ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: markerColor.withOpacity(0.5),
            blurRadius: isInRange ? 15 : 8,
            spreadRadius: isInRange ? 3 : 1,
          ),
        ],
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: wildPokemon.pokemon.spriteUrl,
          fit: BoxFit.cover,
          placeholder:
              (context, url) =>
                  Icon(Icons.catching_pokemon, color: Colors.white, size: 30),
          errorWidget:
              (context, url, error) =>
                  Icon(Icons.catching_pokemon, color: Colors.white, size: 30),
        ),
      ),
    );
  }

  Widget _buildPokemonList(NearbyPokemonController controller) {
    final sortedPokemon = controller.getNearbyPokemonSorted();

    return Container(
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, Color(0xFF1a0033).withOpacity(0.95)],
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.list, color: Colors.cyan, size: 20),
                SizedBox(width: 8),
                Text(
                  'NEARBY LIST',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                Spacer(),
                Text(
                  '${sortedPokemon.length} found',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16),
              itemCount: sortedPokemon.length,
              itemBuilder: (context, index) {
                final wildPokemon = sortedPokemon[index];
                return _buildPokemonCard(wildPokemon, controller);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPokemonCard(
    WildPokemon wildPokemon,
    NearbyPokemonController controller,
  ) {
    final distance = controller.getFormattedDistance(wildPokemon);
    final isInRange = controller.isInBattleRange(wildPokemon);

    return GestureDetector(
      onTap: () => _showPokemonDetail(wildPokemon),
      child: Container(
        width: 140,
        margin: EdgeInsets.only(right: 12, bottom: 8),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              wildPokemon.pokemon.color.withOpacity(0.3),
              wildPokemon.pokemon.color.withOpacity(0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color:
                isInRange
                    ? Colors.green
                    : wildPokemon.pokemon.color.withOpacity(0.5),
            width: isInRange ? 3 : 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: wildPokemon.pokemon.spriteUrl,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Icon(
                        Icons.catching_pokemon,
                        color: wildPokemon.pokemon.color,
                      ),
                ),
              ),
            ),
            SizedBox(height: 8),
            Text(
              wildPokemon.pokemon.displayName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Lv.${wildPokemon.level}',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color:
                    isInRange
                        ? Colors.green.withOpacity(0.3)
                        : Colors.black.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isInRange ? Colors.green : Colors.white24,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isInRange ? Icons.near_me : Icons.location_on,
                    color: isInRange ? Colors.green : Colors.white70,
                    size: 12,
                  ),
                  SizedBox(width: 4),
                  Text(
                    distance,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isInRange ? Colors.green : Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FloatingActionButton(
          heroTag: 'rescan',
          onPressed: _initializeNearby,
          backgroundColor: Colors.green,
          child: Icon(Icons.refresh),
        ),
        SizedBox(height: 12),
        FloatingActionButton(
          heroTag: 'center',
          onPressed: () {
            final controller = context.read<NearbyPokemonController>();
            if (controller.playerLocation != null) {
              _mapController.move(controller.playerLocation!, 14.0);
            }
          },
          backgroundColor: Colors.blue,
          child: Icon(Icons.my_location),
        ),
      ],
    );
  }

  void _showPokemonDetail(WildPokemon wildPokemon) {
    final controller = context.read<NearbyPokemonController>();
    final authController = context.read<AuthController>();
    final isInRange = controller.isInBattleRange(wildPokemon);
    final distance = controller.getFormattedDistance(wildPokemon);
    final isAlreadyUnlocked =
        authController.currentUser?.isPokemonUnlocked(wildPokemon.pokemon.id) ??
        false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  wildPokemon.pokemon.color.withOpacity(0.9),
                  Color(0xFF1a1a2e),
                ],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: wildPokemon.pokemon.spriteUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text(
                    wildPokemon.pokemon.displayName,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Level ${wildPokemon.level} • ${wildPokemon.rarity.displayName}',
                    style: TextStyle(fontSize: 14, color: Colors.white70),
                  ),
                  if (isAlreadyUnlocked) ...[
                    SizedBox(height: 8),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: Colors.green,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Already Unlocked',
                            style: TextStyle(color: Colors.green, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatChip('HP', wildPokemon.pokemon.hp),
                      _buildStatChip('ATK', wildPokemon.pokemon.attack),
                      _buildStatChip('DEF', wildPokemon.pokemon.defense),
                    ],
                  ),
                  SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.cyan,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Distance',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                        Text(
                          distance,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isInRange ? Colors.green : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed:
                          isInRange
                              ? () {
                                Navigator.pop(context);
                                _showPokemonSelectionDialog(wildPokemon);
                              }
                              : null,
                      icon: Icon(isInRange ? Icons.sports_kabaddi : Icons.lock),
                      label: Text(
                        isInRange ? 'START BATTLE' : 'TOO FAR AWAY',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isInRange ? Colors.red : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                  if (!isInRange) ...[
                    SizedBox(height: 8),
                    Text(
                      'Get within 500m to battle',
                      style: TextStyle(fontSize: 12, color: Colors.white60),
                    ),
                  ],
                ],
              ),
            ),
          ),
    );
  }

  Widget _buildStatChip(String label, int value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white60,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 4),
        Text(
          value.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // NEW: Dialog untuk memilih Pokemon yang akan digunakan untuk battle
  void _showPokemonSelectionDialog(WildPokemon wildPokemon) {
    final authController = context.read<AuthController>();
    final pokemonController = context.read<PokemonController>();

    if (authController.currentUser == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Please login first')));
      return;
    }

    // Get list of unlocked Pokemon IDs
    final unlockedIds = authController.currentUser!.unlockedPokemonIds;

    if (unlockedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('You don\'t have any Pokemon yet! Unlock some first.'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    // Get actual Pokemon objects from unlocked IDs
    final unlockedPokemon =
        pokemonController.allPokemon
            .where((p) => unlockedIds.contains(p.id))
            .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1a0033), Color(0xFF2d1b69)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
            ),
            child: Column(
              children: [
                // Header
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: Colors.cyan.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.catching_pokemon,
                        color: Colors.cyan,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Choose Your Pokemon',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Battle against ${wildPokemon.pokemon.displayName}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),

                // Pokemon Grid
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.85,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: unlockedPokemon.length,
                    itemBuilder: (context, index) {
                      final pokemon = unlockedPokemon[index];
                      return _buildPokemonSelectionCard(pokemon, wildPokemon);
                    },
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _buildPokemonSelectionCard(
    pokemon_model.Pokemon pokemon,
    WildPokemon wildPokemon,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context); // Close selection dialog
        _startBattle(wildPokemon, pokemon);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              pokemon.color.withOpacity(0.4),
              pokemon.color.withOpacity(0.2),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: pokemon.color.withOpacity(0.6), width: 2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: pokemon.spriteUrl,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Icon(
                        Icons.catching_pokemon,
                        color: pokemon.color,
                        size: 40,
                      ),
                ),
              ),
            ),
            SizedBox(height: 12),
            Text(
              pokemon.displayName,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMiniStat('HP', pokemon.hp),
                _buildMiniStat('ATK', pokemon.attack),
                _buildMiniStat('DEF', pokemon.defense),
              ],
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Text(
                'SELECT',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniStat(String label, int value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white60,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value.toString(),
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _startBattle(
    WildPokemon wildPokemon,
    pokemon_model.Pokemon selectedPokemon,
  ) async {
    final authController = context.read<AuthController>();
    if (authController.currentUser == null) return;

    // Navigate to battle screen with selected Pokemon vs Wild Pokemon
    final battleResult = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder:
            (context) => BattleGameWidget(
              playerPokemon: selectedPokemon,
              enemyPokemon: wildPokemon.pokemon,
            ),
      ),
    );

    // If won, unlock the wild Pokemon
    if (battleResult == true) {
      context.read<NearbyPokemonController>().defeatPokemon(wildPokemon.id);

      // Unlock Pokemon for user
      final wasAlreadyUnlocked = authController.currentUser!.isPokemonUnlocked(
        wildPokemon.pokemon.id,
      );

      if (!wasAlreadyUnlocked) {
        authController.currentUser!.unlockPokemon(wildPokemon.pokemon.id);
        _showUnlockDialog(wildPokemon.pokemon);
      } else {
        // Show victory message even if already unlocked
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Victory! ${wildPokemon.pokemon.displayName} defeated!',
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _showUnlockDialog(pokemon_model.Pokemon pokemonData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.amber, width: 3),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars, color: Colors.amber, size: 64),
                SizedBox(height: 16),
                Text(
                  'POKEMON UNLOCKED!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                    letterSpacing: 1,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 16),
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: pokemonData.spriteUrl,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  pokemonData.displayName,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'You can now use this Pokemon in battles!',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'AWESOME!',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.cyan),
          SizedBox(height: 20),
          Text(
            'Scanning for Pokemon...',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 64),
          SizedBox(height: 20),
          Text(
            error,
            style: TextStyle(color: Colors.white, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 20),
          ElevatedButton(onPressed: _initializeNearby, child: Text('Retry')),
        ],
      ),
    );
  }

  Widget _buildNoLocationState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_off, color: Colors.orange, size: 64),
          SizedBox(height: 20),
          Text(
            'Location permission required',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          SizedBox(height: 20),
          ElevatedButton(
            onPressed: _initializeNearby,
            child: Text('Grant Permission'),
          ),
        ],
      ),
    );
  }
}
