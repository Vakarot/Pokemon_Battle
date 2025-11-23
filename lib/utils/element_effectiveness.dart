import '../models/element.dart';

class ElementEffectiveness {
  static double getEffectiveness(
    GameElement attackElement,
    GameElement defenseElement,
  ) {
    // Fire effectiveness
    if (attackElement == GameElement.fire) {
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.ice ||
          defenseElement == GameElement.bug ||
          defenseElement == GameElement.steel) {
        return 2.0;
      }
      if (defenseElement == GameElement.water ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.dragon) {
        return 0.5;
      }
    }

    // Water effectiveness
    if (attackElement == GameElement.water) {
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.ground ||
          defenseElement == GameElement.rock) {
        return 2.0;
      }
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.dragon) {
        return 0.5;
      }
    }

    // Grass effectiveness
    if (attackElement == GameElement.grass) {
      if (defenseElement == GameElement.water ||
          defenseElement == GameElement.ground ||
          defenseElement == GameElement.rock) {
        return 2.0;
      }
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.grass ||
          defenseElement == GameElement.poison ||
          defenseElement == GameElement.flying ||
          defenseElement == GameElement.bug ||
          defenseElement == GameElement.dragon ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Electric effectiveness
    if (attackElement == GameElement.electric) {
      if (defenseElement == GameElement.water ||
          defenseElement == GameElement.flying) {
        return 2.0;
      }
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.electric ||
          defenseElement == GameElement.dragon) {
        return 0.5;
      }
      if (defenseElement == GameElement.ground) {
        return 0.0; // No effect
      }
    }

    // Ice effectiveness
    if (attackElement == GameElement.ice) {
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.ground ||
          defenseElement == GameElement.flying ||
          defenseElement == GameElement.dragon) {
        return 2.0;
      }
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.water ||
          defenseElement == GameElement.ice ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Fighting effectiveness
    if (attackElement == GameElement.fighting) {
      if (defenseElement == GameElement.normal ||
          defenseElement == GameElement.ice ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.dark ||
          defenseElement == GameElement.steel) {
        return 2.0;
      }
      if (defenseElement == GameElement.poison ||
          defenseElement == GameElement.flying ||
          defenseElement == GameElement.psychic ||
          defenseElement == GameElement.bug ||
          defenseElement == GameElement.fairy) {
        return 0.5;
      }
      if (defenseElement == GameElement.ghost) {
        return 0.0; // No effect
      }
    }

    // Poison effectiveness
    if (attackElement == GameElement.poison) {
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.fairy) {
        return 2.0;
      }
      if (defenseElement == GameElement.poison ||
          defenseElement == GameElement.ground ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.ghost) {
        return 0.5;
      }
      if (defenseElement == GameElement.steel) {
        return 0.0; // No effect
      }
    }

    // Ground effectiveness
    if (attackElement == GameElement.ground) {
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.electric ||
          defenseElement == GameElement.poison ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.steel) {
        return 2.0;
      }
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.bug) {
        return 0.5;
      }
      if (defenseElement == GameElement.flying) {
        return 0.0; // No effect
      }
    }

    // Flying effectiveness
    if (attackElement == GameElement.flying) {
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.fighting ||
          defenseElement == GameElement.bug) {
        return 2.0;
      }
      if (defenseElement == GameElement.electric ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Psychic effectiveness
    if (attackElement == GameElement.psychic) {
      if (defenseElement == GameElement.fighting ||
          defenseElement == GameElement.poison) {
        return 2.0;
      }
      if (defenseElement == GameElement.psychic ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
      if (defenseElement == GameElement.dark) {
        return 0.0; // No effect
      }
    }

    // Bug effectiveness
    if (attackElement == GameElement.bug) {
      if (defenseElement == GameElement.grass ||
          defenseElement == GameElement.psychic ||
          defenseElement == GameElement.dark) {
        return 2.0;
      }
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.fighting ||
          defenseElement == GameElement.poison ||
          defenseElement == GameElement.flying ||
          defenseElement == GameElement.ghost ||
          defenseElement == GameElement.steel ||
          defenseElement == GameElement.fairy) {
        return 0.5;
      }
    }

    // Rock effectiveness
    if (attackElement == GameElement.rock) {
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.ice ||
          defenseElement == GameElement.flying ||
          defenseElement == GameElement.bug) {
        return 2.0;
      }
      if (defenseElement == GameElement.fighting ||
          defenseElement == GameElement.ground ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Ghost effectiveness
    if (attackElement == GameElement.ghost) {
      if (defenseElement == GameElement.psychic ||
          defenseElement == GameElement.ghost) {
        return 2.0;
      }
      if (defenseElement == GameElement.dark) {
        return 0.5;
      }
      if (defenseElement == GameElement.normal) {
        return 0.0; // No effect
      }
    }

    // Dragon effectiveness
    if (attackElement == GameElement.dragon) {
      if (defenseElement == GameElement.dragon) {
        return 2.0;
      }
      if (defenseElement == GameElement.steel) {
        return 0.5;
      }
      if (defenseElement == GameElement.fairy) {
        return 0.0; // No effect
      }
    }

    // Dark effectiveness
    if (attackElement == GameElement.dark) {
      if (defenseElement == GameElement.psychic ||
          defenseElement == GameElement.ghost) {
        return 2.0;
      }
      if (defenseElement == GameElement.fighting ||
          defenseElement == GameElement.dark ||
          defenseElement == GameElement.fairy) {
        return 0.5;
      }
    }

    // Steel effectiveness
    if (attackElement == GameElement.steel) {
      if (defenseElement == GameElement.ice ||
          defenseElement == GameElement.rock ||
          defenseElement == GameElement.fairy) {
        return 2.0;
      }
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.water ||
          defenseElement == GameElement.electric ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Fairy effectiveness
    if (attackElement == GameElement.fairy) {
      if (defenseElement == GameElement.fighting ||
          defenseElement == GameElement.dragon ||
          defenseElement == GameElement.dark) {
        return 2.0;
      }
      if (defenseElement == GameElement.fire ||
          defenseElement == GameElement.poison ||
          defenseElement == GameElement.steel) {
        return 0.5;
      }
    }

    // Normal effectiveness
    return 1.0;
  }
}
