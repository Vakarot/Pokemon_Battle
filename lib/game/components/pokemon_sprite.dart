import 'package:flutter/material.dart';
import 'package:flame/components.dart';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:http/http.dart' as http;
import '../../models/pokemon_model.dart';
import '../battle_game.dart';

class PokemonSprite extends PositionComponent {
  final Pokemon pokemon;
  final bool isEnemy;
  final BattleGame game;
  Vector2 originalPosition;

  SpriteComponent? sprite;
  PositionComponent? _fallbackContainer;
  late TextComponent nameText;
  bool _isLoading = true;

  PokemonSprite({
    required this.pokemon,
    required Vector2 position,
    required this.isEnemy,
    required this.game,
  }) : originalPosition = position.clone(),
       super(position: position);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    await _loadSprite();
    await _createNameLabel();

    size = Vector2(120, 120);
    anchor = Anchor.center;

    playIdleAnimation();
  }

  Future<void> _loadSprite() async {
    try {
      // Mengambil gambar dari URL
      final image = await _loadImageFromNetwork(pokemon.spriteUrl);

      if (image != null) {
        sprite = SpriteComponent(
          sprite: Sprite(image),
          size: Vector2(120, 120),
          anchor: Anchor.center,
        );
        await add(sprite!);
        _isLoading = false;
      } else {
        await _createFallbackSprite();
      }
    } catch (e) {
      print('Error loading Pokemon sprite: $e');
      await _createFallbackSprite();
    }
  }

  Future<ui.Image?> _loadImageFromNetwork(String url) async {
    try {
      // Mengambil gambar dari URL
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final codec = await ui.instantiateImageCodec(bytes);
        final frameInfo = await codec.getNextFrame();
        return frameInfo.image;
      }
    } catch (e) {
      print('Failed to load image from network: $e');
    }
    return null;
  }

  Future<void> _createFallbackSprite() async {
    _isLoading = false;

    final container = PositionComponent(
      size: Vector2(100, 100),
      anchor: Anchor.center,
    );

    // menambahkan lingkaran berwarna sebagai latar belakang
    final circle = CircleComponent(
      radius: 50,
      paint: Paint()..color = pokemon.color,
      anchor: Anchor.center,
    );
    await container.add(circle);

    // pokemon icon
    final textPainter = TextPaint(
      style: TextStyle(fontSize: 40, color: Colors.white),
    );

    final iconText = TextComponent(
      text: '🎮',
      textRenderer: textPainter,
      anchor: Anchor.center,
    );
    await container.add(iconText);

    sprite = null;
    await add(container);
    _fallbackContainer = container;
  }

  Future<void> _createNameLabel() async {
    final nameBackground = RectangleComponent(
      size: Vector2(140, 30),
      paint: Paint()..color = Colors.black.withOpacity(0.7),
      anchor: Anchor.center,
      position: Vector2(0, -80),
    );
    await add(nameBackground);

    nameText = TextComponent(
      text: pokemon.displayName,
      textRenderer: TextPaint(
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              blurRadius: 4.0,
              color: pokemon.color,
              offset: const Offset(0, 0),
            ),
          ],
        ),
      ),
      anchor: Anchor.center,
      position: Vector2(0, -80),
    );
    await add(nameText);
  }

  Future<void> playAttackAnimation() async {
    final targetX = isEnemy ? position.x - 80 : position.x + 80;
    final targetPos = Vector2(targetX, position.y);

    // animasi maju
    for (int i = 0; i < 10; i++) {
      position.lerp(targetPos, 0.1);
      await Future.delayed(const Duration(milliseconds: 20));
    }

    // animasi shake
    final animatedComponent = sprite ?? _fallbackContainer;
    if (animatedComponent != null) {
      for (int i = 0; i < 3; i++) {
        animatedComponent.angle = 0.3;
        await Future.delayed(const Duration(milliseconds: 50));
        animatedComponent.angle = -0.3;
        await Future.delayed(const Duration(milliseconds: 50));
      }
      animatedComponent.angle = 0;
    }

    // animasi mundur
    for (int i = 0; i < 10; i++) {
      position.lerp(originalPosition, 0.1);
      await Future.delayed(const Duration(milliseconds: 20));
    }
    position = originalPosition.clone();
  }

  Future<void> playHitAnimation() async {
    // Flash effect

    if (sprite != null) {
      for (int i = 0; i < 3; i++) {
        sprite!.paint.color = Colors.red.withOpacity(0.7);
        await Future.delayed(const Duration(milliseconds: 100));
        sprite!.paint.color = Colors.white;
        await Future.delayed(const Duration(milliseconds: 100));
      }
    } else if (_fallbackContainer != null) {
      for (int i = 0; i < 3; i++) {
        _fallbackContainer!;
        await Future.delayed(const Duration(milliseconds: 100));
        _fallbackContainer!;
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    // efek shake
    for (int i = 0; i < 5; i++) {
      position.x += 8;
      await Future.delayed(const Duration(milliseconds: 30));
      position.x -= 8;
      await Future.delayed(const Duration(milliseconds: 30));
    }
    position = originalPosition.clone();
  }

  void playIdleAnimation() async {
    int frame = 0;
    while (true) {
      if (!isMounted) break;
      position.y = originalPosition.y + sin(frame * 0.1) * 8;
      frame++;
      await Future.delayed(const Duration(milliseconds: 50));
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);

    // menampilkan efek loading
    if (_isLoading) {
      final paint =
          Paint()
            ..color = pokemon.color.withOpacity(0.5)
            ..style = PaintingStyle.fill;

      canvas.drawCircle(Offset(size.x / 2, size.y / 2), 30, paint);

      // menampilkan teks loading
      final textPainter = TextPainter(
        text: TextSpan(
          text: '...',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          size.x / 2 - textPainter.width / 2,
          size.y / 2 - textPainter.height / 2,
        ),
      );
    }
  }
}
