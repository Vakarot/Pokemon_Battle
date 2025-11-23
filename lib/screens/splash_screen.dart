import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../controllers/pokemon_controller.dart';
import '../controllers/auth_controller.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  String _statusText = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initializeApp();
  }

  void _initAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    _controller.forward();
  }

  Future<void> _initializeApp() async {
    try {
      // inisialisasi AuthController dan PokemonController secara berurutan
      setState(() => _statusText = 'Checking session...');
      await Future.delayed(Duration.zero);
      final authController = context.read<AuthController>();
      final hasSession = await authController.initializeAuth();

      setState(() => _statusText = 'Loading Pokemon...');
      final pokemonController = context.read<PokemonController>();
      await pokemonController.initialize();

      // animasi
      await Future.delayed(const Duration(milliseconds: 1500));

      // navigasi berdasarkan status session
      if (mounted) {
        if (hasSession) {
          // jika ada session, langsung ke home
          setState(() => _statusText = 'Welcome back, Trainer!');
          await Future.delayed(const Duration(milliseconds: 500));

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        } else {
          // jika tidak ada session, ke login
          setState(() => _statusText = 'Ready to start!');
          await Future.delayed(const Duration(milliseconds: 500));

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      }
    } catch (e) {
      print('Error initializing app: $e');
      setState(() => _statusText = 'Error: Retrying...');

      if (mounted) {
        // Tampilkan error dan coba lagi
        await Future.delayed(const Duration(seconds: 2));
        _initializeApp();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1a0033), Color(0xFF2d1b69), Color(0xFF0f4c5c)],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ScaleTransition(scale: _scaleAnimation, child: _buildLogo()),
                  const SizedBox(height: 60),
                  _buildLoadingIndicator(),
                  const SizedBox(height: 20),
                  _buildLoadingText(),
                  const SizedBox(height: 40),
                  _buildProgressInfo(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 150,
          height: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF00d9ff), Color(0xFF8b5cf6)],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.cyan.withOpacity(0.5),
                blurRadius: 40,
                spreadRadius: 10,
              ),
              BoxShadow(
                color: Colors.purple.withOpacity(0.3),
                blurRadius: 60,
                spreadRadius: 20,
              ),
            ],
          ),
          child: Icon(Icons.catching_pokemon, size: 80, color: Colors.white),
        ),
        const SizedBox(height: 24),
        ShaderMask(
          shaderCallback:
              (bounds) => LinearGradient(
                colors: [
                  Color(0xFF00d9ff),
                  Color(0xFFa78bfa),
                  Color(0xFFfbbf24),
                ],
              ).createShader(bounds),
          child: Text(
            'POKEMON\nBATTLE',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 4,
              height: 1.2,
              shadows: [
                Shadow(
                  blurRadius: 20.0,
                  color: Colors.cyan.withOpacity(0.8),
                  offset: const Offset(0, 0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.cyan.withOpacity(0.3),
                Colors.purple.withOpacity(0.3),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.cyan.withOpacity(0.5), width: 2),
          ),
          child: Text(
            'GEN 1 EDITION',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white,
              letterSpacing: 2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingIndicator() {
    return SizedBox(
      width: 60,
      height: 60,
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
        strokeWidth: 6,
      ),
    );
  }

  Widget _buildLoadingText() {
    return Consumer2<PokemonController, AuthController>(
      builder: (context, pokemonController, authController, _) {
        String text = _statusText;

        if (pokemonController.isLoading) {
          text = 'Catching Pokemon...';
        } else if (pokemonController.cachedCount > 0 &&
            _statusText.contains('Loading')) {
          text = 'Found ${pokemonController.cachedCount} Pokemon!';
        }

        return Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 18,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
          ),
        );
      },
    );
  }

  Widget _buildProgressInfo() {
    return Consumer<PokemonController>(
      builder: (context, pokemonController, _) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (pokemonController.isLoading) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: pokemonController.cacheProgress / 100,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  '${pokemonController.cacheProgress}%',
                  style: TextStyle(
                    color: Colors.cyan.shade300,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
