import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:math';
import '../models/pokemon_model.dart';
import '../controllers/pokemon_controller.dart';
import '../controllers/auth_controller.dart';
import '../widgets/battle_game_widget.dart';

class PokemonSelectionScreen extends StatefulWidget {
  const PokemonSelectionScreen({super.key});

  @override
  State<PokemonSelectionScreen> createState() => _PokemonSelectionScreenState();
}

class _PokemonSelectionScreenState extends State<PokemonSelectionScreen> {
  Pokemon? selectedPokemon;
  String searchQuery = '';
  String selectedTypeFilter = 'All';

  @override
  void initState() {
    super.initState();
    // memuat ulang daftar Pokemon saat layar ditampilkan
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PokemonController>().refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade900,
              Colors.blue.shade900,
              Colors.teal.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildSearchBar(),
              _buildTypeFilter(),
              _buildPokemonGrid(),
              _buildStartButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih Pokemon',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black.withOpacity(0.5),
                        offset: const Offset(2, 2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Consumer2<PokemonController, AuthController>(
                  builder: (context, pokemonCtrl, authCtrl, _) {
                    final unlockedCount =
                        authCtrl.currentUser?.unlockedPokemonIds.length ?? 0;
                    final totalCount = pokemonCtrl.allPokemon.length;
                    return Text(
                      '$unlockedCount/$totalCount Pokemon unlocked',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                      ),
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

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: TextField(
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search Pokemon...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          prefixIcon: Icon(Icons.search, color: Colors.white.withOpacity(0.7)),
          filled: true,
          fillColor: Colors.white.withOpacity(0.1),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: Colors.white.withOpacity(0.3),
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.cyan, width: 2),
          ),
        ),
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildTypeFilter() {
    final types = [
      'All',
      'Normal',
      'Fire',
      'Water',
      'Grass',
      'Electric',
      'Ice',
      'Fighting',
      'Poison',
      'Ground',
      'Flying',
      'Psychic',
      'Bug',
      'Rock',
      'Ghost',
      'Dragon',
      'Dark',
      'Steel',
      'Fairy',
    ];

    return Container(
      height: 50,
      margin: EdgeInsets.symmetric(vertical: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 24),
        itemCount: types.length,
        itemBuilder: (context, index) {
          final type = types[index];
          final isSelected = selectedTypeFilter == type;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedTypeFilter = type;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 12),
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient:
                    isSelected
                        ? LinearGradient(
                          colors: [Colors.cyan.shade600, Colors.blue.shade600],
                        )
                        : null,
                color: isSelected ? null : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color:
                      isSelected ? Colors.cyan : Colors.white.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  type,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPokemonGrid() {
    return Expanded(
      child: Consumer2<PokemonController, AuthController>(
        builder: (context, pokemonController, authController, _) {
          if (pokemonController.isLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.cyan),
                  SizedBox(height: 16),
                  Text(
                    'Loading Pokemon...\n${pokemonController.cacheProgress}%',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              ),
            );
          }

          final unlockedIds =
              authController.currentUser?.unlockedPokemonIds ?? [];
          var pokemonList = pokemonController.allPokemon;

          if (searchQuery.isNotEmpty) {
            pokemonList = pokemonController.searchPokemon(
              searchQuery,
              unlockedIds,
            );
          } else {
            pokemonList = pokemonController.allPokemon;
          }

          if (selectedTypeFilter != 'All') {
            pokemonList =
                pokemonList.where((p) {
                  return p.types.any(
                    (t) => t.toLowerCase() == selectedTypeFilter.toLowerCase(),
                  );
                }).toList();
          }

          pokemonList.sort((a, b) {
            final aUnlocked = unlockedIds.contains(a.id);
            final bUnlocked = unlockedIds.contains(b.id);

            if (aUnlocked && !bUnlocked) return -1;
            if (!aUnlocked && bUnlocked) return 1;
            return a.id.compareTo(b.id);
          });

          if (pokemonList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, color: Colors.white54, size: 64),
                  SizedBox(height: 16),
                  Text(
                    'No Pokemon found',
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: pokemonList.length,
            itemBuilder: (context, index) {
              final pokemon = pokemonList[index];
              final isUnlocked = unlockedIds.contains(pokemon.id);
              final isSelected = selectedPokemon == pokemon;
              return _buildPokemonCard(pokemon, isSelected, isUnlocked);
            },
          );
        },
      ),
    );
  }

  Widget _buildPokemonCard(Pokemon pokemon, bool isSelected, bool isUnlocked) {
    return GestureDetector(
      onTap:
          isUnlocked
              ? () {
                setState(() {
                  selectedPokemon = pokemon;
                });
              }
              : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors:
                isSelected
                    ? [
                      pokemon.color.withOpacity(0.6),
                      pokemon.color.withOpacity(0.3),
                    ]
                    : [
                      Colors.white.withOpacity(isUnlocked ? 0.2 : 0.05),
                      Colors.white.withOpacity(isUnlocked ? 0.1 : 0.02),
                    ],
          ),
          border: Border.all(
            color:
                isSelected
                    ? pokemon.color
                    : Colors.white.withOpacity(isUnlocked ? 0.3 : 0.1),
            width: isSelected ? 4 : 2,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow:
              isSelected
                  ? [
                    BoxShadow(
                      color: pokemon.color.withOpacity(0.5),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ]
                  : [],
        ),
        child: Stack(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPokemonImage(pokemon, isUnlocked),
                const SizedBox(height: 12),
                _buildPokemonName(pokemon, isUnlocked),
                if (isUnlocked) ...[
                  _buildPokemonTypes(pokemon),
                  const SizedBox(height: 8),
                  _buildPokemonStats(pokemon),
                ],
              ],
            ),
            if (!isUnlocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock, color: Colors.white54, size: 48),
                      SizedBox(height: 8),
                      Text(
                        'Locked',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'Defeat in\nNearby Mode',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white38, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPokemonImage(Pokemon pokemon, bool isUnlocked) {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(isUnlocked ? 0.2 : 0.05),
      ),
      child: ClipOval(
        child:
            isUnlocked
                ? CachedNetworkImage(
                  imageUrl: pokemon.spriteUrl,
                  fit: BoxFit.cover,
                  placeholder:
                      (context, url) => Center(
                        child: CircularProgressIndicator(
                          color: pokemon.color,
                          strokeWidth: 2,
                        ),
                      ),
                  errorWidget:
                      (context, url, error) => Icon(
                        Icons.catching_pokemon,
                        size: 60,
                        color: pokemon.color,
                      ),
                )
                : Icon(Icons.catching_pokemon, size: 60, color: Colors.white24),
      ),
    );
  }

  Widget _buildPokemonName(Pokemon pokemon, bool isUnlocked) {
    return Text(
      isUnlocked ? pokemon.displayName : '???',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: isUnlocked ? Colors.white : Colors.white38,
        shadows: [
          Shadow(blurRadius: 5.0, color: Colors.black.withOpacity(0.5)),
        ],
      ),
    );
  }

  Widget _buildPokemonTypes(Pokemon pokemon) {
    return Wrap(
      spacing: 4,
      children:
          pokemon.types.map((type) {
            return Container(
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: pokemon.color.withOpacity(0.8),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                type.toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }).toList(),
    );
  }

  Widget _buildPokemonStats(Pokemon pokemon) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat('HP', pokemon.hp),
        _buildStat('ATK', pokemon.attack),
        _buildStat('DEF', pokemon.defense),
      ],
    );
  }

  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.7),
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Consumer<PokemonController>(
        builder: (context, pokemonController, _) {
          return ElevatedButton(
            onPressed:
                selectedPokemon == null
                    ? null
                    : () {
                      // Pilih random enemy dari enemyPokemon list
                      final enemyList = pokemonController.enemyPokemon;

                      if (enemyList.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('No enemy Pokemon available'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      final randomEnemy =
                          enemyList[Random().nextInt(enemyList.length)];

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => BattleGameWidget(
                                playerPokemon: selectedPokemon!,
                                enemyPokemon: randomEnemy,
                              ),
                        ),
                      );
                    },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 60),
              backgroundColor:
                  selectedPokemon != null ? Colors.red : Colors.grey,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(width: 8),
                Text(
                  'MULAI BATTLE!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
