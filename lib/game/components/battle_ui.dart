import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import '../../models/pokemon_model.dart';
import '../../models/element.dart';
import '../battle_game.dart';
import 'dart:math' as math;

class BattleUI extends Component with HasGameRef<BattleGame> {
  @override
  final BattleGame game;
  double _animationTime = 0;

  BattleUI({required this.game});

  @override
  void update(double dt) {
    super.update(dt);
    if (game.battleEnded) {
      _animationTime += dt;
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    final size = gameRef.size;

    // hp musuh
    _drawHPBar(
      canvas,
      Vector2(size.x * 0.32, size.y * 0.1),
      game.enemy,
      size.x * 0.6,
      true,
    );

    // hp pemain
    _drawHPBar(
      canvas,
      Vector2(size.x * 0.68, size.y * 0.8),
      game.player,
      size.x * 0.6,
      false,
    );

    // battle log
    _drawBattleLog(canvas, size);

    // skill buttons atau dialog akhir battle
    if (game.battleEnded) {
      _drawEndBattleDialog(canvas, size);
    } else if (game.isPlayerTurn && !game.isAnimating) {
      _drawSkillButtons(canvas, size);
    }
  }

  void _drawHPBar(
    Canvas canvas,
    Vector2 position,
    Pokemon pokemon,
    double width,
    bool isEnemy,
  ) {
    // HP bar background
    final bgRect = Rect.fromLTWH(position.x - width / 2, position.y, width, 28);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect.inflate(4), const Radius.circular(20)),
      Paint()..color = Colors.black.withOpacity(0.7),
    );

    // HP fill
    final hpWidth = width * pokemon.hpPercentage;
    final hpColor =
        pokemon.hpPercentage > 0.5
            ? Colors.greenAccent
            : pokemon.hpPercentage > 0.25
            ? Colors.orangeAccent
            : Colors.redAccent;
    final hpRect = Rect.fromLTWH(
      position.x - width / 2,
      position.y,
      hpWidth,
      28,
    );
    final gradient = LinearGradient(
      colors: [hpColor.withOpacity(0.9), hpColor.withOpacity(0.6)],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(hpRect, const Radius.circular(16)),
      Paint()..shader = gradient.createShader(hpRect),
    );

    // border HP bar
    canvas.drawRRect(
      RRect.fromRectAndRadius(bgRect, const Radius.circular(16)),
      Paint()
        ..shader = LinearGradient(
          colors: [Colors.white.withOpacity(0.3), Colors.transparent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bgRect)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // HP Text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '${pokemon.currentHp}/${pokemon.hp}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          shadows: [
            Shadow(blurRadius: 6, color: Colors.black87, offset: Offset(1, 2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(position.x - textPainter.width / 2, position.y + 4),
    );
  }

  void _drawBattleLog(Canvas canvas, Vector2 size) {
    final rect = Rect.fromLTWH(size.x * 0.1, size.y * 0.45, size.x * 0.8, 100);

    // efek blur background
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(25)),
      Paint()
        ..color = Colors.black.withOpacity(0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(25)),
      Paint()
        ..color = Colors.white.withOpacity(0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: game.battleLog,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w500,
          height: 1.5,
          shadows: [
            Shadow(blurRadius: 5, color: Colors.black54, offset: Offset(1, 2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      maxLines: 3,
    );
    textPainter.layout(maxWidth: size.x * 0.7);
    textPainter.paint(
      canvas,
      Offset(
        size.x / 2 - textPainter.width / 2,
        rect.top + rect.height / 2 - textPainter.height / 2,
      ),
    );
  }

  void _drawSkillButtons(Canvas canvas, Vector2 size) {
    final buttonWidth = 140.0;
    final buttonHeight = 60.0;
    final spacing = 12.0;
    final startY = size.y - 100;

    final totalWidth =
        buttonWidth * game.player.skills.length +
        spacing * (game.player.skills.length - 1);

    for (int i = 0; i < game.player.skills.length; i++) {
      final skill = game.player.skills[i];
      final x = size.x / 2 - totalWidth / 2 + i * (buttonWidth + spacing);
      final rect = Rect.fromLTWH(x, startY, buttonWidth, buttonHeight);

      // Neon border
      final neonColor = _getElementColor(skill.element);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(4), const Radius.circular(18)),
        Paint()
          ..color = neonColor.withOpacity(0.3)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
      );

      // Gradient button
      final gradient = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [neonColor.withOpacity(0.9), neonColor.withOpacity(0.6)],
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(18)),
        Paint()..shader = gradient.createShader(rect),
      );

      // Text skill
      final namePainter = TextPainter(
        text: TextSpan(
          text: skill.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                blurRadius: 4,
                color: Colors.black87,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      );
      namePainter.layout(maxWidth: buttonWidth - 10);
      namePainter.paint(
        canvas,
        Offset(x + buttonWidth / 2 - namePainter.width / 2, startY + 12),
      );

      final powerPainter = TextPainter(
        text: TextSpan(
          text: '⚡ ${skill.power}',
          style: const TextStyle(
            color: Colors.yellowAccent,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            shadows: [
              Shadow(
                blurRadius: 4,
                color: Colors.black54,
                offset: Offset(1, 1),
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      powerPainter.layout();
      powerPainter.paint(
        canvas,
        Offset(x + buttonWidth / 2 - powerPainter.width / 2, startY + 35),
      );
    }

    // tombol menyerah
    _drawSurrenderButton(canvas, size, startY);
  }

  void _drawSurrenderButton(Canvas canvas, Vector2 size, double skillButtonY) {
    final buttonWidth = 110.0;
    final buttonHeight = 50.0;
    final x = size.x - buttonWidth - 15;
    final y = 15.0;

    final rect = Rect.fromLTWH(x, y, buttonWidth, buttonHeight);

    // menampilkan efek glow
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.inflate(3), const Radius.circular(16)),
      Paint()
        ..color = Colors.red.withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 10),
    );

    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.red.shade600.withOpacity(0.95),
        Colors.red.shade800.withOpacity(0.9),
      ],
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      Paint()..shader = gradient.createShader(rect),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(16)),
      Paint()
        ..color = Colors.white.withOpacity(0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(text: '🏳️ ', style: const TextStyle(fontSize: 18)),
          TextSpan(
            text: 'Menyerah',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              shadows: [
                Shadow(
                  blurRadius: 3,
                  color: Colors.black54,
                  offset: Offset(1, 1),
                ),
              ],
            ),
          ),
        ],
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        x + buttonWidth / 2 - textPainter.width / 2,
        y + buttonHeight / 2 - textPainter.height / 2,
      ),
    );
  }

  Color _getElementColor(GameElement element) {
    switch (element) {
      case GameElement.fire:
        return Colors.deepOrangeAccent;
      case GameElement.water:
        return Colors.lightBlueAccent;
      case GameElement.grass:
        return Colors.lightGreenAccent;
      case GameElement.electric:
        return Colors.amberAccent;
      case GameElement.ice:
        return Colors.cyanAccent;
      case GameElement.fighting:
        return Colors.red.shade700;
      case GameElement.poison:
        return Colors.purpleAccent;
      case GameElement.ground:
        return Colors.brown.shade400;
      case GameElement.flying:
        return Colors.lightBlue.shade300;
      case GameElement.psychic:
        return Colors.pinkAccent;
      case GameElement.bug:
        return Colors.lime;
      case GameElement.rock:
        return Colors.grey.shade600;
      case GameElement.ghost:
        return Colors.deepPurple.shade400;
      case GameElement.dragon:
        return Colors.indigo.shade400;
      case GameElement.dark:
        return Colors.grey.shade800;
      case GameElement.steel:
        return Colors.blueGrey.shade400;
      case GameElement.fairy:
        return Colors.pink.shade300;
      case GameElement.normal:
        return Colors.grey;
    }
  }

  void _drawEndBattleDialog(Canvas canvas, Vector2 size) {
    // Animasi overlay gelap dengan blur
    final overlayOpacity = 0.7 + math.sin(_animationTime * 2) * 0.05;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, size.y),
      Paint()
        ..color = Colors.black.withOpacity(overlayOpacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    // Partikel/efek kemenangan
    _drawVictoryParticles(canvas, size);

    final dialogWidth = math.min(size.x * 0.85, 420.0);
    final dialogHeight = math.min(size.y * 0.65, 480.0);
    final dialogRect = Rect.fromCenter(
      center: Offset(size.x / 2, size.y / 2 + 20),
      width: dialogWidth,
      height: dialogHeight,
    );

    // Glowing border
    final glowSize = 8 + math.sin(_animationTime * 3) * 3;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        dialogRect.inflate(glowSize),
        const Radius.circular(35),
      ),
      Paint()
        ..color = (game.battleLog.contains('Menang')
                ? Colors.amber
                : Colors.red)
            .withOpacity(0.4)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowSize),
    );

    // dialog utama
    canvas.drawRRect(
      RRect.fromRectAndRadius(dialogRect, const Radius.circular(30)),
      Paint()
        ..shader = LinearGradient(
          colors: [
            Colors.white.withOpacity(0.98),
            Colors.grey.shade50.withOpacity(0.95),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(dialogRect),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(dialogRect, const Radius.circular(30)),
      Paint()
        ..color =
            game.battleLog.contains('Menang')
                ? Colors.amber.shade700
                : Colors.red.shade700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Victory/Defeat
    _drawResultBadge(canvas, size, dialogRect);

    // Main message
    _drawMainMessage(canvas, size, dialogRect);

    // Stats section
    _drawBattleStats(canvas, size, dialogRect);

    // Action buttons
    _drawDialogButtons(canvas, size, dialogRect);
  }

  void _drawVictoryParticles(Canvas canvas, Vector2 size) {
    if (!game.battleLog.contains('Menang')) return;

    final random = math.Random(42);
    for (int i = 0; i < 20; i++) {
      final x = random.nextDouble() * size.x;
      final baseY = random.nextDouble() * size.y;
      final y = baseY - (_animationTime * 50 + i * 10) % size.y;
      final starSize = 3 + random.nextDouble() * 4;
      final opacity = (math.sin(_animationTime * 3 + i) * 0.5 + 0.5);

      _drawStar(
        canvas,
        Offset(x, y),
        starSize,
        Colors.amber.withOpacity(opacity * 0.8),
      );
    }
  }

  void _drawStar(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    for (int i = 0; i < 5; i++) {
      final angle = (i * 4 * math.pi / 5) - math.pi / 2;
      final x = center.dx + size * math.cos(angle);
      final y = center.dy + size * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _drawResultBadge(Canvas canvas, Vector2 size, Rect dialogRect) {
    final isVictory = game.battleLog.contains('Menang');
    final badgeSize = 100.0;
    final badgeCenter = Offset(dialogRect.center.dx, dialogRect.top + 55);

    // skala animasi
    final scale = 1.0 + math.sin(_animationTime * 4) * 0.08;

    canvas.save();
    canvas.translate(badgeCenter.dx, badgeCenter.dy);
    canvas.scale(scale);
    canvas.translate(-badgeCenter.dx, -badgeCenter.dy);

    final badgeRect = Rect.fromCenter(
      center: badgeCenter,
      width: badgeSize,
      height: badgeSize,
    );

    canvas.drawCircle(
      badgeCenter,
      badgeSize / 2 + 8,
      Paint()
        ..color = (isVictory ? Colors.amber : Colors.red).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );

    canvas.drawCircle(
      badgeCenter,
      badgeSize / 2,
      Paint()
        ..shader = RadialGradient(
          colors:
              isVictory
                  ? [Colors.amber.shade300, Colors.amber.shade700]
                  : [Colors.red.shade300, Colors.red.shade700],
        ).createShader(badgeRect),
    );

    canvas.drawCircle(
      badgeCenter,
      badgeSize / 2,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );

    final iconPainter = TextPainter(
      text: TextSpan(
        text: isVictory ? '👑' : '💀',
        style: const TextStyle(fontSize: 45),
      ),
      textDirection: TextDirection.ltr,
    );
    iconPainter.layout();
    iconPainter.paint(
      canvas,
      Offset(
        badgeCenter.dx - iconPainter.width / 2,
        badgeCenter.dy - iconPainter.height / 2,
      ),
    );

    canvas.restore();
  }

  void _drawMainMessage(Canvas canvas, Vector2 size, Rect dialogRect) {
    final isVictory = game.battleLog.contains('Menang');

    final titlePainter = TextPainter(
      text: TextSpan(
        text: isVictory ? 'KEMENANGAN!' : 'KEKALAHAN!',
        style: TextStyle(
          color: isVictory ? Colors.amber.shade800 : Colors.red.shade800,
          fontSize: 32,
          fontWeight: FontWeight.w900,
          letterSpacing: 2,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black26, offset: Offset(2, 2)),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    titlePainter.layout();
    titlePainter.paint(
      canvas,
      Offset(
        dialogRect.center.dx - titlePainter.width / 2,
        dialogRect.top + 115,
      ),
    );

    final subtitlePainter = TextPainter(
      text: TextSpan(
        text: isVictory ? 'Pertarungan Epik!' : 'Jangan Menyerah!',
        style: TextStyle(
          color: Colors.grey.shade700,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    subtitlePainter.layout();
    subtitlePainter.paint(
      canvas,
      Offset(
        dialogRect.center.dx - subtitlePainter.width / 2,
        dialogRect.top + 155,
      ),
    );
  }

  void _drawBattleStats(Canvas canvas, Vector2 size, Rect dialogRect) {
    final statsY = dialogRect.center.dy - 20;
    final statBoxWidth = dialogRect.width * 0.85;
    final statBoxRect = Rect.fromLTWH(
      dialogRect.center.dx - statBoxWidth / 2,
      statsY,
      statBoxWidth,
      100,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(statBoxRect, const Radius.circular(20)),
      Paint()..color = Colors.grey.shade100,
    );

    canvas.drawLine(
      Offset(dialogRect.center.dx, statsY + 10),
      Offset(dialogRect.center.dx, statsY + 90),
      Paint()
        ..color = Colors.grey.shade300
        ..strokeWidth = 2,
    );

    // Player stats
    _drawStatColumn(
      canvas,
      '🎮 Pemain',
      '${game.player.currentHp} HP',
      Offset(dialogRect.center.dx - statBoxWidth / 4, statsY + 30),
      Colors.blue.shade700,
    );

    // Enemy stats
    _drawStatColumn(
      canvas,
      '👾 Musuh',
      '${game.enemy.currentHp} HP',
      Offset(dialogRect.center.dx + statBoxWidth / 4, statsY + 30),
      Colors.red.shade700,
    );
  }

  void _drawStatColumn(
    Canvas canvas,
    String label,
    String value,
    Offset center,
    Color color,
  ) {
    final labelPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: Colors.grey.shade600,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    labelPainter.layout();
    labelPainter.paint(
      canvas,
      Offset(center.dx - labelPainter.width / 2, center.dy),
    );

    final valuePainter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    valuePainter.layout();
    valuePainter.paint(
      canvas,
      Offset(center.dx - valuePainter.width / 2, center.dy + 25),
    );
  }

  void _drawDialogButtons(Canvas canvas, Vector2 size, Rect dialogRect) {
    final buttonWidth = 160.0;
    final buttonHeight = 55.0;
    final spacing = 20.0;
    final buttonsY = dialogRect.bottom - 75;

    final buttons = [
      {
        'icon': '🔄',
        'label': 'Main Lagi',
        'color': Colors.green,
        'x': dialogRect.center.dx - buttonWidth - spacing / 2,
      },
      {
        'icon': '🏠',
        'label': 'Menu Utama',
        'color': Colors.blue,
        'x': dialogRect.center.dx + spacing / 2,
      },
    ];

    for (var b in buttons) {
      final rect = Rect.fromLTWH(
        b['x'] as double,
        buttonsY,
        buttonWidth,
        buttonHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect.translate(0, 3),
          const Radius.circular(16),
        ),
        Paint()..color = Colors.black.withOpacity(0.2),
      );

      final glowOpacity = 0.3 + math.sin(_animationTime * 5) * 0.1;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect.inflate(2), const Radius.circular(16)),
        Paint()
          ..color = (b['color'] as Color).withOpacity(glowOpacity)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6),
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              (b['color'] as Color).withOpacity(0.9),
              (b['color'] as Color).withOpacity(0.7),
            ],
          ).createShader(rect),
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(16)),
        Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${b['icon']} ',
              style: const TextStyle(fontSize: 18),
            ),
            TextSpan(
              text: b['label'] as String,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          rect.left + buttonWidth / 2 - textPainter.width / 2,
          buttonsY + buttonHeight / 2 - textPainter.height / 2,
        ),
      );
    }
  }

  void updateUI() {}
}
