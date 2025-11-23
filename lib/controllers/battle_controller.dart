import 'package:flutter/foundation.dart';
import '../models/pokemon_model.dart';
import '../models/skill.dart';
import '../utils/element_effectiveness.dart';
import 'dart:math';

enum BattleState {
  idle,
  playerTurn,
  enemyTurn,
  playerAttacking,
  enemyAttacking,
  victory,
  defeat,
}

class BattleController extends ChangeNotifier {
  Pokemon? _playerPokemon;
  Pokemon? _enemyPokemon;
  BattleState _state = BattleState.idle;
  String _battleLog = '';
  int _turnCount = 0;

  Pokemon? get playerPokemon => _playerPokemon;
  Pokemon? get enemyPokemon => _enemyPokemon;
  BattleState get state => _state;
  String get battleLog => _battleLog;
  int get turnCount => _turnCount;
  bool get isBattleActive =>
      _state != BattleState.victory &&
      _state != BattleState.defeat &&
      _state != BattleState.idle;

  void initBattle(Pokemon player, Pokemon enemy) {
    _playerPokemon = player;
    _enemyPokemon = enemy;
    _playerPokemon!.resetHp();
    _enemyPokemon!.resetHp();
    _state = BattleState.playerTurn;
    _turnCount = 0;
    _battleLog =
        'Battle started!\n${player.displayName} VS ${enemy.displayName}';
    notifyListeners();
  }

  // player menggunakan skill
  Future<void> useSkill(Skill skill) async {
    if (_state != BattleState.playerTurn) return;
    if (_playerPokemon == null || _enemyPokemon == null) return;

    _state = BattleState.playerAttacking;
    notifyListeners();

    // kalkulasi damage
    final damage = _calculateDamage(_playerPokemon!, _enemyPokemon!, skill);

    // memberikan damage
    _enemyPokemon!.takeDamage(damage);

    // memperbarui log
    final effectiveness = ElementEffectiveness.getEffectiveness(
      skill.element,
      _enemyPokemon!.primaryElement,
    );
    String effectText = '';
    if (effectiveness > 1.5) {
      effectText = ' It\'s super effective!';
    } else if (effectiveness < 0.75) {
      effectText = ' It\'s not very effective...';
    }

    _battleLog =
        '${_playerPokemon!.displayName} used ${skill.name}!\n'
        'Enemy took $damage damage!$effectText';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // mengecek apakah musuh telah dikalahkan
    if (!_enemyPokemon!.isAlive) {
      _state = BattleState.victory;
      _battleLog = 'Victory!\n${_playerPokemon!.displayName} won the battle!';
      notifyListeners();
      return;
    }

    // giliran musuh
    await _enemyTurn();
  }

  // giliran musuh
  Future<void> _enemyTurn() async {
    _state = BattleState.enemyTurn;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 1000));

    if (_enemyPokemon == null || _playerPokemon == null) return;

    _state = BattleState.enemyAttacking;
    notifyListeners();

    // memilih skill acak
    final skills = _enemyPokemon!.skills;
    final skill = skills[Random().nextInt(skills.length)];

    // kalkulasi damage
    final damage = _calculateDamage(_enemyPokemon!, _playerPokemon!, skill);

    // memberikan damage
    _playerPokemon!.takeDamage(damage);

    // memperbarui log
    _battleLog =
        '${_enemyPokemon!.displayName} used ${skill.name}!\n'
        'You took $damage damage!';
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    // mengecek apakah pemain telah dikalahkan
    if (!_playerPokemon!.isAlive) {
      _state = BattleState.defeat;
      _battleLog = 'Defeat!\n${_playerPokemon!.displayName} fainted!';
      notifyListeners();
      return;
    }

    // Kembali ke giliran pemain
    _turnCount++;
    _state = BattleState.playerTurn;
    _battleLog = 'Your turn!\nChoose an attack!';
    notifyListeners();
  }

  // kalkulasi damage
  int _calculateDamage(Pokemon attacker, Pokemon defender, Skill skill) {
    // Base damage formula
    double baseDamage = (skill.power + attacker.attack - defender.defense)
        .toDouble()
        .clamp(5.0, double.infinity);

    // Element effectiveness
    final effectiveness = ElementEffectiveness.getEffectiveness(
      skill.element,
      defender.primaryElement,
    );

    // faktor acak
    final randomFactor = 0.85 + Random().nextDouble() * 0.15;

    // Final damage
    return (baseDamage * effectiveness * randomFactor).toInt();
  }

  // Reset battle
  void resetBattle(Pokemon newEnemy) {
    if (_playerPokemon != null) {
      _playerPokemon!.resetHp();
    }
    _enemyPokemon = newEnemy;
    _enemyPokemon!.resetHp();
    _state = BattleState.playerTurn;
    _turnCount = 0;
    _battleLog =
        'New battle!\n${_playerPokemon!.displayName} VS ${newEnemy.displayName}';
    notifyListeners();
  }

  // Surrender
  void surrender() {
    _state = BattleState.defeat;
    _battleLog = 'You surrendered!\nBattle ended.';
    notifyListeners();
  }

  // End battle
  void endBattle() {
    _state = BattleState.idle;
    _playerPokemon = null;
    _enemyPokemon = null;
    _battleLog = '';
    _turnCount = 0;
    notifyListeners();
  }

  // memperoleh hasil battle
  bool? getBattleResult() {
    if (_state == BattleState.victory) return true;
    if (_state == BattleState.defeat) return false;
    return null;
  }
}
