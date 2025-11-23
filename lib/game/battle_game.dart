import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:provider/provider.dart';
import 'dart:math';
import '../models/pokemon_model.dart';
import '../models/skill.dart';
import '../controllers/auth_controller.dart';
import '../game/components/pokemon_sprite.dart';
import '../game/components/battle_ui.dart';
import '../utils/element_effectiveness.dart';

class BattleGame extends FlameGame with TapDetector {
  final Pokemon playerPokemon;
  final Pokemon enemyPokemon;
  final BuildContext context;
  late Pokemon player;
  late Pokemon enemy;
  late BattleUI battleUI;

  PokemonSprite? playerSprite;
  PokemonSprite? enemySprite;
  SpriteComponent? background;

  String battleLog = 'Battle dimulai!';
  bool isPlayerTurn = true;
  bool isAnimating = false;
  bool battleEnded = false;

  BattleGame({
    required this.playerPokemon,
    required this.enemyPokemon,
    required this.context,
  });

  @override
  void onTapDown(TapDownInfo info) {
    super.onTapDown(info);

    if (battleEnded) {
      _handleEndBattleButtons(info);
      return;
    }

    if (!isPlayerTurn || isAnimating) return;

    if (_handleSurrenderButton(info)) {
      return;
    }

    _handleSkillButtons(info);
  }

  bool _handleSurrenderButton(TapDownInfo info) {
    final buttonWidth = 110.0;
    final buttonHeight = 50.0;
    final x = size.x - buttonWidth - 15;
    final y = 15.0;

    final surrenderRect = Rect.fromLTWH(x, y, buttonWidth, buttonHeight);

    if (surrenderRect.contains(info.eventPosition.global.toOffset())) {
      _showSurrenderDialog();
      return true;
    }
    return false;
  }

  void _showSurrenderDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Text('🏳️', style: TextStyle(fontSize: 28)),
              SizedBox(width: 10),
              Text(
                'Menyerah?',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
              ),
            ],
          ),
          content: Text(
            'Apakah Anda yakin ingin menyerah dan kembali ke menu utama?',
            style: TextStyle(fontSize: 16, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(
                'Tidak',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                // Return false untuk indicate surrender/loss
                Navigator.of(context).pop(false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
              ),
              child: Text(
                'Ya, Menyerah',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _handleEndBattleButtons(TapDownInfo info) {
    final buttonWidth = 160.0;
    final buttonHeight = 55.0;
    final spacing = 20.0;

    // kalkulasi posisi tombol
    final dialogHeight = min(size.y * 0.65, 480.0);
    final dialogCenterY = size.y / 2 + 20;
    final dialogBottom = dialogCenterY + dialogHeight / 2;
    final buttonsY = dialogBottom - 75;

    // tombol retry (Coba Lagi)
    final retryRect = Rect.fromLTWH(
      size.x / 2 - buttonWidth - spacing / 2,
      buttonsY,
      buttonWidth,
      buttonHeight,
    );

    // Menu button (Menu Utama)
    final menuRect = Rect.fromLTWH(
      size.x / 2 + spacing / 2,
      buttonsY,
      buttonWidth,
      buttonHeight,
    );

    if (retryRect.contains(info.eventPosition.global.toOffset())) {
      resetBattle();
      return;
    }

    if (menuRect.contains(info.eventPosition.global.toOffset())) {
      // Return battle result when going back to menu
      Navigator.of(context).pop(battleEnded && player.isAlive);
      return;
    }
  }

  void _handleSkillButtons(TapDownInfo info) {
    final buttonWidth = 140.0;
    final buttonHeight = 60.0;
    final spacing = 12.0;
    final startY = size.y - 100;

    final totalWidth =
        buttonWidth * player.skills.length +
        spacing * (player.skills.length - 1);

    for (int i = 0; i < player.skills.length; i++) {
      final skill = player.skills[i];
      final x = size.x / 2 - totalWidth / 2 + i * (buttonWidth + spacing);

      final buttonRect = Rect.fromLTWH(x, startY, buttonWidth, buttonHeight);

      if (buttonRect.contains(info.eventPosition.global.toOffset())) {
        useSkill(skill);
        break;
      }
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await _loadBackground();
    _initializePokemon();
    await _createPokemonSprites();
    await _createUI();
  }

  Future<void> _loadBackground() async {
    try {
      final bgSprite = await loadSprite('battle_bg2.png');
      background = SpriteComponent(
        sprite: bgSprite,
        size: size,
        position: Vector2.zero(),
        priority: -1,
      );
      await add(background!);
    } catch (e) {
      final bgRect = RectangleComponent(
        size: size,
        position: Vector2.zero(),
        paint: Paint()..color = Colors.green.shade700,
        priority: -1,
      );
      await add(bgRect);
    }
  }

  void _initializePokemon() {
    // Copy player Pokemon data
    player = Pokemon(
      id: playerPokemon.id,
      name: playerPokemon.name,
      spriteUrl: playerPokemon.spriteUrl,
      types: playerPokemon.types,
      hp: playerPokemon.hp,
      attack: playerPokemon.attack,
      defense: playerPokemon.defense,
      speed: playerPokemon.speed,
    );

    // Use the provided enemy Pokemon (wild Pokemon)
    enemy = Pokemon(
      id: enemyPokemon.id,
      name: enemyPokemon.name,
      spriteUrl: enemyPokemon.spriteUrl,
      types: enemyPokemon.types,
      hp: enemyPokemon.hp,
      attack: enemyPokemon.attack,
      defense: enemyPokemon.defense,
      speed: enemyPokemon.speed,
    );
  }

  Future<void> _createPokemonSprites() async {
    playerSprite = PokemonSprite(
      pokemon: player,
      position: Vector2(size.x * 0.33, size.y * 0.87),
      isEnemy: false,
      game: this,
    );

    enemySprite = PokemonSprite(
      pokemon: enemy,
      position: Vector2(size.x * 1.02, size.y * 0.45),
      isEnemy: true,
      game: this,
    );

    await add(playerSprite!);
    await add(enemySprite!);
  }

  Future<void> _createUI() async {
    battleUI = BattleUI(game: this);
    await add(battleUI);
  }

  double calculateDamage(Pokemon attacker, Pokemon defender, Skill skill) {
    double baseDamage =
        (skill.power + attacker.attack - defender.defense).toDouble();
    double effectiveness = ElementEffectiveness.getEffectiveness(
      skill.element,
      defender.primaryElement,
    );
    return max(5.0, baseDamage * effectiveness);
  }

  void useSkill(Skill skill) async {
    if (!isPlayerTurn || isAnimating) return;

    isAnimating = true;
    battleUI.updateUI();

    await playerSprite?.playAttackAnimation();

    int damage = calculateDamage(player, enemy, skill).toInt();
    enemy.takeDamage(damage);

    await enemySprite?.playHitAnimation();

    double effectiveness = ElementEffectiveness.getEffectiveness(
      skill.element,
      enemy.primaryElement,
    );
    String effectText = '';
    if (effectiveness > 1) effectText = ' Super efektif!';
    if (effectiveness < 1) effectText = ' Tidak efektif...';

    battleLog =
        '${player.displayName} menggunakan ${skill.name}!\nMusuh menerima $damage damage!$effectText';
    isPlayerTurn = false;
    battleUI.updateUI();

    await Future.delayed(const Duration(seconds: 2));

    if (enemy.isAlive) {
      enemyTurn();
    } else {
      endBattle(true);
    }
  }

  void enemyTurn() async {
    final skill = enemy.skills[Random().nextInt(enemy.skills.length)];

    await enemySprite?.playAttackAnimation();

    int damage = calculateDamage(enemy, player, skill).toInt();
    player.takeDamage(damage);

    await playerSprite?.playHitAnimation();

    battleLog =
        '${enemy.displayName} menggunakan ${skill.name}!\nAnda menerima $damage damage!';
    battleUI.updateUI();

    await Future.delayed(const Duration(seconds: 2));

    if (player.isAlive) {
      isPlayerTurn = true;
      isAnimating = false;
      battleLog = 'Giliran Anda!';
      battleUI.updateUI();
    } else {
      endBattle(false);
    }
  }

  void endBattle(bool playerWon) {
    isAnimating = true;
    battleEnded = true;
    battleLog = playerWon ? '🎉 Anda Menang! 🎉' : '💀 Anda Kalah! 💀';
    battleUI.updateUI();

    // menyimpan statistik battle
    try {
      final authController = context.read<AuthController>();
      authController.updateBattleStats(isWin: playerWon);
    } catch (e) {
      print('Error saving battle stats: $e');
    }
  }

  void resetBattle() {
    player.resetHp();
    enemy.resetHp();

    battleLog = 'Battle dimulai!';
    isPlayerTurn = true;
    isAnimating = false;
    battleEnded = false;
    battleUI.updateUI();
  }
}
