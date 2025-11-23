import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import '../models/pokemon_model.dart';
import '../game/battle_game.dart';

class BattleGameWidget extends StatelessWidget {
  final Pokemon playerPokemon;
  final Pokemon enemyPokemon;

  const BattleGameWidget({
    super.key,
    required this.playerPokemon,
    required this.enemyPokemon,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: GameWidget(
          game: BattleGame(
            playerPokemon: playerPokemon,
            enemyPokemon: enemyPokemon,
            context: context,
          ),
        ),
      ),
    );
  }
}
