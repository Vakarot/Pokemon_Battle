import 'element.dart';

class Skill {
  final String name;
  final GameElement element;
  final int power;
  final String type;

  Skill({
    required this.name,
    required this.element,
    required this.power,
    this.type = 'attack',
  });
}
