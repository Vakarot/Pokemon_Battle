import 'package:hive/hive.dart';
import 'package:flutter/material.dart';
import 'element.dart';
import 'skill.dart';

part 'pokemon_model.g.dart';

@HiveType(typeId: 0)
class Pokemon extends HiveObject {
  @HiveField(0)
  final int id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String spriteUrl;

  @HiveField(3)
  final List<String> types;

  @HiveField(4)
  final int hp;

  @HiveField(5)
  final int attack;

  @HiveField(6)
  final int defense;

  @HiveField(7)
  final int speed;

  @HiveField(8)
  int currentHp;

  Pokemon({
    required this.id,
    required this.name,
    required this.spriteUrl,
    required this.types,
    required this.hp,
    required this.attack,
    required this.defense,
    required this.speed,
    int? currentHp,
  }) : currentHp = currentHp ?? hp;

  // mengkonversi tipe utama ke elemen game
  GameElement get primaryElement {
    if (types.isEmpty) return GameElement.normal;

    final type = types[0].toLowerCase();
    switch (type) {
      case 'fire':
        return GameElement.fire;
      case 'water':
        return GameElement.water;
      case 'grass':
        return GameElement.grass;
      case 'electric':
        return GameElement.electric;
      case 'ice':
        return GameElement.ice;
      case 'fighting':
        return GameElement.fighting;
      case 'poison':
        return GameElement.poison;
      case 'ground':
        return GameElement.ground;
      case 'flying':
        return GameElement.flying;
      case 'psychic':
        return GameElement.psychic;
      case 'bug':
        return GameElement.bug;
      case 'rock':
        return GameElement.rock;
      case 'ghost':
        return GameElement.ghost;
      case 'dragon':
        return GameElement.dragon;
      case 'dark':
        return GameElement.dark;
      case 'steel':
        return GameElement.steel;
      case 'fairy':
        return GameElement.fairy;
      default:
        return GameElement.normal;
    }
  }

  Color get color {
    switch (primaryElement) {
      case GameElement.fire:
        return Colors.deepOrange;
      case GameElement.water:
        return Colors.blue;
      case GameElement.grass:
        return Colors.green;
      case GameElement.electric:
        return Colors.yellow;
      case GameElement.ice:
        return Colors.cyan;
      case GameElement.fighting:
        return Colors.red.shade900;
      case GameElement.poison:
        return Colors.purple;
      case GameElement.ground:
        return Colors.brown;
      case GameElement.flying:
        return Colors.lightBlue.shade200;
      case GameElement.psychic:
        return Colors.pink;
      case GameElement.bug:
        return Colors.lightGreen;
      case GameElement.rock:
        return Colors.grey.shade700;
      case GameElement.ghost:
        return Colors.deepPurple;
      case GameElement.dragon:
        return Colors.indigo;
      case GameElement.dark:
        return Colors.grey.shade900;
      case GameElement.steel:
        return Colors.blueGrey;
      case GameElement.fairy:
        return Colors.pink.shade200;
      case GameElement.normal:
        return Colors.grey;
    }
  }

  // menghasilkan daftar skill berdasarkan elemen dan attack stat
  List<Skill> get skills {
    final element = primaryElement;
    return [
      Skill(
        name: _getSkillName(element, 0),
        element: element,
        power: (attack * 0.8).toInt(),
      ),
      Skill(
        name: _getSkillName(element, 1),
        element: element,
        power: (attack * 1.0).toInt(),
      ),
      Skill(
        name: _getSkillName(element, 2),
        element: element,
        power: (attack * 1.3).toInt(),
      ),
    ];
  }

  String _getSkillName(GameElement element, int index) {
    final skillNames = {
      GameElement.normal: ['Tackle', 'Quick Attack', 'Hyper Beam'],
      GameElement.fire: ['Ember', 'Flame Burst', 'Fire Blast'],
      GameElement.water: ['Water Gun', 'Bubble Beam', 'Hydro Pump'],
      GameElement.grass: ['Vine Whip', 'Razor Leaf', 'Solar Beam'],
      GameElement.electric: ['Thunder Shock', 'Spark', 'Thunderbolt'],
      GameElement.ice: ['Powder Snow', 'Ice Beam', 'Blizzard'],
      GameElement.fighting: ['Low Kick', 'Karate Chop', 'Close Combat'],
      GameElement.poison: ['Poison Sting', 'Sludge', 'Sludge Bomb'],
      GameElement.ground: ['Mud Slap', 'Dig', 'Earthquake'],
      GameElement.flying: ['Gust', 'Wing Attack', 'Sky Attack'],
      GameElement.psychic: ['Confusion', 'Psybeam', 'Psychic'],
      GameElement.bug: ['Bug Bite', 'Pin Missile', 'Bug Buzz'],
      GameElement.rock: ['Rock Throw', 'Rock Slide', 'Stone Edge'],
      GameElement.ghost: ['Lick', 'Shadow Ball', 'Shadow Claw'],
      GameElement.dragon: ['Dragon Rage', 'Dragon Breath', 'Dragon Claw'],
      GameElement.dark: ['Bite', 'Feint Attack', 'Dark Pulse'],
      GameElement.steel: ['Metal Claw', 'Iron Head', 'Flash Cannon'],
      GameElement.fairy: ['Fairy Wind', 'Draining Kiss', 'Moonblast'],
    };

    return skillNames[element]?[index] ?? 'Attack';
  }

  double get hpPercentage => currentHp / hp;
  bool get isAlive => currentHp > 0;

  void takeDamage(int damage) {
    currentHp = (currentHp - damage).clamp(0, hp);
  }

  void heal(int amount) {
    currentHp = (currentHp + amount).clamp(0, hp);
  }

  void resetHp() {
    currentHp = hp;
  }

  // menampilkan nama dengan huruf kapital di awal
  String get displayName {
    return name[0].toUpperCase() + name.substring(1);
  }
}
