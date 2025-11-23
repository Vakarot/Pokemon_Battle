import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';
import '../services/encryption_service.dart';
import '../services/session_service.dart';

class AuthController extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;

  Future<bool> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      // mengecek apakah ada sesi yang aktif
      _currentUser = await SessionService.getCurrentUser();

      if (_currentUser != null) {
        print('✅ Session restored for ${_currentUser!.username}');
        await SessionService.updateActivity();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        print('ℹ️ No active session');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      print('❌ Error initializing auth: $e');
      _errorMessage = 'Failed to restore session';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> login(
    String username,
    String password, {
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // melakukan hash pada password sebelum verifikasi
      final hashedPassword = EncryptionService.hashPassword(password);
      final user = await DatabaseService.loginUser(
        username.trim(),
        hashedPassword,
      );

      if (user != null) {
        _currentUser = user;

        await SessionService.createSession(user, rememberMe: rememberMe);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid username or password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Login failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // melakukan hash pada password sebelum penyimpanan
      final hashedPassword = EncryptionService.hashPassword(password);
      final success = await DatabaseService.registerUser(
        username.trim(),
        hashedPassword,
      );

      if (success) {
        // Auto login setelah registrasi
        final user = await DatabaseService.getUser(username.trim());
        if (user != null) {
          _currentUser = user;

          await SessionService.createSession(user, rememberMe: true);

          _isLoading = false;
          notifyListeners();
          return true;
        }
      }

      _errorMessage = 'Username already exists';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Registration failed: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout and clear session
  Future<void> logout() async {
    try {
      await SessionService.clearSession();
      _currentUser = null;
      _errorMessage = null;
      print('✅ Logout successful');
      notifyListeners();
    } catch (e) {
      print('❌ Logout error: $e');
      _errorMessage = 'Logout failed';
      notifyListeners();
    }
  }

  /// Update user stats setelah battle
  void updateBattleStats({required bool isWin}) {
    if (_currentUser != null) {
      if (isWin) {
        _currentUser!.addWin();
      } else {
        _currentUser!.addLoss();
      }
      SessionService.updateActivity();
      notifyListeners();
    }
  }

  /// PokéCoin operations
  void addPokeCoins(int amount) {
    if (_currentUser != null) {
      _currentUser!.addPokeCoins(amount);
      notifyListeners();
    }
  }

  void spendPokeCoins(int amount) {
    if (_currentUser != null && _currentUser!.canAfford(amount)) {
      _currentUser!.spendPokeCoins(amount);
      notifyListeners();
    }
  }

  bool canAfford(int amount) {
    return _currentUser?.canAfford(amount) ?? false;
  }

  /// Region operations
  void updateRegion(String region) {
    if (_currentUser != null) {
      _currentUser!.updateRegion(region);
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
    if (_currentUser != null) {
      final user = await DatabaseService.getUser(_currentUser!.username);
      if (user != null) {
        _currentUser = user;
        await SessionService.updateActivity();
        notifyListeners();
      }
    }
  }

  /// mengecek apakah session masih valid
  Future<bool> validateSession() async {
    final user = await SessionService.getCurrentUser();
    if (user == null) {
      _currentUser = null;
      notifyListeners();
      return false;
    }
    return true;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Map<String, dynamic> getSessionInfo() {
    return SessionService.getSessionInfo();
  }

  bool isSessionExpiringSoon() {
    return SessionService.isSessionExpiringSoon();
  }

  Future<void> refreshSession() async {
    await SessionService.refreshSession();
  }
}
