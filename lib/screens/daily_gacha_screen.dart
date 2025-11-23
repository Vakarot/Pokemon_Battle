import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:async';
import 'dart:math';
import '../controllers/auth_controller.dart';
import '../controllers/pokemon_controller.dart';
import '../models/pokemon_model.dart';
import '../services/notification_service.dart';

class DailyGachaScreen extends StatefulWidget {
  const DailyGachaScreen({super.key});

  @override
  State<DailyGachaScreen> createState() => _DailyGachaScreenState();
}

class _DailyGachaScreenState extends State<DailyGachaScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  bool _isSpinning = false;
  Pokemon? _resultPokemon;
  String _rarity = '';
  Timer? _countdownTimer;
  Duration _remainingTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimer() {
    _countdownTimer = Timer.periodic(Duration(seconds: 1), (timer) {
      final authController = context.read<AuthController>();
      final user = authController.currentUser;

      if (user != null && !user.canDoGacha()) {
        setState(() {
          _remainingTime = user.getRemainingGachaCooldown();
        });
      } else {
        setState(() {
          _remainingTime = Duration.zero;
        });
      }
    });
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
          child: Consumer<AuthController>(
            builder: (context, authController, _) {
              final user = authController.currentUser;
              final canSpin = user?.canDoGacha() ?? false;

              return Column(
                children: [
                  _buildHeader(context),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: IntrinsicHeight(
                              child:
                                  _resultPokemon == null
                                      ? _buildGachaWheel(canSpin)
                                      : _buildResult(),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  if (!canSpin && _resultPokemon == null) ...[
                    _buildCooldownTimer(),
                    SizedBox(height: 12),
                    _buildInstantGachaButton(),
                  ],
                  if (canSpin || _resultPokemon != null)
                    _buildActionButton(canSpin),
                  SizedBox(height: 24),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
                  'DAILY GACHA',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Spin once every 24 hours!',
                  style: TextStyle(fontSize: 14, color: Colors.white70),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber, width: 2),
            ),
            child: Icon(Icons.card_giftcard, color: Colors.amber, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildGachaWheel(bool canSpin) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * pi * 5,
                child: Container(
                  width: 250,
                  height: 250,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [
                        Colors.amber,
                        Colors.orange,
                        Colors.red,
                        Colors.purple,
                        Colors.blue,
                        Colors.cyan,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyan.withOpacity(0.5),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF1a1a2e),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.catching_pokemon,
                          size: 100,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 40),
          if (!_isSpinning) ...[
            Text(
              canSpin ? 'Ready to Spin!' : 'Come back later!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 16),
            _buildRarityInfo(),
          ] else ...[
            CircularProgressIndicator(color: Colors.cyan),
            SizedBox(height: 16),
            Text(
              'Spinning...',
              style: TextStyle(fontSize: 20, color: Colors.white70),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRarityInfo() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            'Drop Rates',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 16),
          _buildRarityRow('Common', '80%', Colors.grey),
          _buildRarityRow('Rare', '15%', Colors.blue),
          _buildRarityRow('Legendary', '5%', Colors.amber),
        ],
      ),
    );
  }

  Widget _buildRarityRow(String rarity, String chance, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              rarity,
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),
          Text(
            chance,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: _getRarityColors()),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _rarity.toUpperCase(),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
          ),
          SizedBox(height: 24),
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.1),
              boxShadow: [
                BoxShadow(
                  color: _getRarityColors()[0].withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: _resultPokemon!.spriteUrl,
                fit: BoxFit.cover,
                placeholder:
                    (context, url) => Center(
                      child: CircularProgressIndicator(color: Colors.cyan),
                    ),
                errorWidget:
                    (context, url, error) => Icon(
                      Icons.catching_pokemon,
                      size: 100,
                      color: _resultPokemon!.color,
                    ),
              ),
            ),
          ),
          SizedBox(height: 24),
          Text(
            _resultPokemon!.displayName,
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children:
                _resultPokemon!.types.map((type) {
                  return Container(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: _resultPokemon!.color.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      type.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  );
                }).toList(),
          ),
          SizedBox(height: 24),
          Container(
            margin: EdgeInsets.symmetric(horizontal: 24),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatChip('HP', _resultPokemon!.hp),
                _buildStatChip('ATK', _resultPokemon!.attack),
                _buildStatChip('DEF', _resultPokemon!.defense),
              ],
            ),
          ),
        ],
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

  Widget _buildCooldownTimer() {
    String formatDuration(Duration duration) {
      String twoDigits(int n) => n.toString().padLeft(2, '0');
      String hours = twoDigits(duration.inHours);
      String minutes = twoDigits(duration.inMinutes.remainder(60));
      String seconds = twoDigits(duration.inSeconds.remainder(60));
      return '$hours:$minutes:$seconds';
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.orange.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: Colors.orange, size: 32),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next Gacha Available In:',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                SizedBox(height: 4),
                Text(
                  formatDuration(_remainingTime),
                  style: TextStyle(
                    color: Colors.orange,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstantGachaButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton.icon(
        onPressed: _showAdRewardDialog,
        icon: Icon(Icons.video_library, size: 24),
        label: Text(
          'WATCH AD FOR INSTANT GACHA',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.purple.shade700,
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 5,
        ),
      ),
    );
  }

  Widget _buildActionButton(bool canSpin) {
    if (_resultPokemon != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ElevatedButton.icon(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.check_circle),
          label: Text('COLLECT POKEMON'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            minimumSize: Size(double.infinity, 60),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton.icon(
        onPressed: canSpin && !_isSpinning ? _spinGacha : null,
        icon: Icon(_isSpinning ? Icons.hourglass_empty : Icons.casino),
        label: Text(_isSpinning ? 'SPINNING...' : 'SPIN GACHA'),
        style: ElevatedButton.styleFrom(
          backgroundColor: canSpin ? Colors.cyan : Colors.grey,
          minimumSize: Size(double.infinity, 60),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  void _showAdRewardDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFF1a1a2e),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.purple.withOpacity(0.5), width: 2),
            ),
            title: Row(
              children: [
                Icon(Icons.video_library, color: Colors.purple, size: 28),
                SizedBox(width: 12),
                Text(
                  'Watch Ad',
                  style: TextStyle(color: Colors.white, fontSize: 20),
                ),
              ],
            ),
            content: Text(
              'Watch a short video ad to reset your gacha cooldown instantly?\n\nYou will receive a notification when ready!',
              style: TextStyle(color: Colors.white70, fontSize: 14),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('CANCEL', style: TextStyle(color: Colors.white54)),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _simulateAdWatch();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                child: Text('WATCH AD'),
              ),
            ],
          ),
    );
  }

  Future<void> _simulateAdWatch() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Center(
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Color(0xFF1a1a2e),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.purple),
                  SizedBox(height: 16),
                  Text('Loading ad...', style: TextStyle(color: Colors.white)),
                ],
              ),
            ),
          ),
    );

    // simulasi iklan
    await Future.delayed(Duration(seconds: 3));

    if (!mounted) return;
    Navigator.pop(context);

    // Reset gacha cooldown
    final authController = context.read<AuthController>();
    authController.currentUser?.resetGachaCooldown();

    // Send notifikasi
    await NotificationService().showNotification(
      id: 5,
      title: 'Gacha Ready!',
      body: 'Your daily gacha has been unlocked! Tap to spin now.',
      payload: 'instant_gacha',
    );

    // Show success
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text('Gacha unlocked! You can spin now.')),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
      ),
    );

    setState(() {});
  }

  Future<void> _spinGacha() async {
    setState(() {
      _isSpinning = true;
    });

    // animasi putar
    await _rotationController.forward(from: 0);

    // dapatkan Pokemon hasil gacha
    final pokemonController = context.read<PokemonController>();
    final result = _getRandomPokemon(pokemonController.allPokemon);

    await Future.delayed(Duration(milliseconds: 500));

    setState(() {
      _resultPokemon = result['pokemon'];
      _rarity = result['rarity'];
      _isSpinning = false;
    });

    // Update user
    final authController = context.read<AuthController>();
    authController.currentUser?.updateLastGachaTime();
    authController.currentUser?.addCollectedPokemon(_resultPokemon!.id);

    authController.currentUser?.unlockPokemon(_resultPokemon!.id);

    // jika Legendary, kirim notifikasi khusus
    if (_rarity == 'Legendary') {
      NotificationService().showRarePokemonNotification(
        _resultPokemon!.displayName,
      );
    }
  }

  Map<String, dynamic> _getRandomPokemon(List<Pokemon> allPokemon) {
    if (allPokemon.isEmpty) {
      return {'pokemon': null, 'rarity': 'Common'};
    }

    final random = Random().nextDouble();
    String rarity;
    List<Pokemon> pool;

    if (random < 0.05) {
      // 5% Legendary (Pokemon 101-151)
      rarity = 'Legendary';
      pool = allPokemon.where((p) => p.id > 100 && p.id <= 151).toList();
      if (pool.isEmpty) pool = allPokemon;
    } else if (random < 0.20) {
      // 15% Rare (Pokemon 51-100)
      rarity = 'Rare';
      pool = allPokemon.where((p) => p.id > 50 && p.id <= 100).toList();
      if (pool.isEmpty) pool = allPokemon;
    } else {
      // 80% Common (Pokemon 1-50)
      rarity = 'Common';
      pool = allPokemon.where((p) => p.id >= 1 && p.id <= 50).toList();
      if (pool.isEmpty) pool = allPokemon;
    }

    final pokemon = pool[Random().nextInt(pool.length)];
    return {'pokemon': pokemon, 'rarity': rarity};
  }

  List<Color> _getRarityColors() {
    switch (_rarity) {
      case 'Legendary':
        return [Colors.amber, Colors.orange];
      case 'Rare':
        return [Colors.blue, Colors.purple];
      default:
        return [Colors.grey, Colors.blueGrey];
    }
  }
}
