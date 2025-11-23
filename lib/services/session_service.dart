import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class SessionService {
  static const String sessionBoxName = 'user_session';
  static const String currentUserKey = 'current_user';
  static const String sessionTokenKey = 'session_token';
  static const String lastLoginKey = 'last_login';
  static const String rememberMeKey = 'remember_me';

  static Box? _sessionBox;

  /// Inisialisasi session service
  static Future<void> init() async {
    _sessionBox = await Hive.openBox(sessionBoxName);
    print('✅ SessionService initialized');
  }

  /// membuat sesi baru untuk user yang login
  static Future<void> createSession(
    User user, {
    bool rememberMe = false,
  }) async {
    try {
      final sessionToken = _generateSessionToken(user.username);
      final now = DateTime.now();

      await _sessionBox!.put(currentUserKey, user.username);
      await _sessionBox!.put(sessionTokenKey, sessionToken);
      await _sessionBox!.put(lastLoginKey, now.toIso8601String());
      await _sessionBox!.put(rememberMeKey, rememberMe);

      print('✅ Session created for ${user.username} (Remember: $rememberMe)');
    } catch (e) {
      print('❌ Error creating session: $e');
      rethrow;
    }
  }

  /// mengambil user yang sedang login
  static Future<User?> getCurrentUser() async {
    try {
      final username = _sessionBox!.get(currentUserKey);
      if (username == null) {
        print('ℹ️ No active session found');
        return null;
      }

      // Validasi session
      if (!await _isSessionValid()) {
        print('⚠️ Session expired');
        await clearSession();
        return null;
      }

      // mengambil user dari database
      final user = await DatabaseService.getUser(username);
      if (user == null) {
        print('⚠️ User not found in database');
        await clearSession();
        return null;
      }

      print('✅ Active session restored for $username');
      return user;
    } catch (e) {
      print('❌ Error getting current user: $e');
      return null;
    }
  }

  /// mengecek apakah user sudah login
  static bool isLoggedIn() {
    return _sessionBox!.get(currentUserKey) != null;
  }

  /// Validasi session (cek masa berlaku dan integritas)
  static Future<bool> _isSessionValid() async {
    try {
      final lastLoginStr = _sessionBox!.get(lastLoginKey);
      final rememberMe = _sessionBox!.get(rememberMeKey, defaultValue: false);
      final sessionToken = _sessionBox!.get(sessionTokenKey);
      final username = _sessionBox!.get(currentUserKey);

      if (lastLoginStr == null || sessionToken == null || username == null) {
        return false;
      }

      final lastLogin = DateTime.parse(lastLoginStr);
      final now = DateTime.now();
      final difference = now.difference(lastLogin);

      // Cek masa berlaku session
      final maxDuration = rememberMe ? Duration(days: 30) : Duration(days: 7);

      if (difference > maxDuration) {
        print('⚠️ Session expired (${difference.inDays} days old)');
        return false;
      }

      // validasi token session
      final expectedToken = _generateSessionToken(username);
      if (sessionToken != expectedToken) {
        print('⚠️ Invalid session token');
        return false;
      }

      return true;
    } catch (e) {
      print('❌ Error validating session: $e');
      return false;
    }
  }

  /// memperbarui waktu aktivitas terakhir
  static Future<void> updateActivity() async {
    try {
      if (isLoggedIn()) {
        await _sessionBox!.put(lastLoginKey, DateTime.now().toIso8601String());
      }
    } catch (e) {
      print('❌ Error updating activity: $e');
    }
  }

  /// logout user dan menghapus sesi
  static Future<void> clearSession() async {
    try {
      await _sessionBox!.delete(currentUserKey);
      await _sessionBox!.delete(sessionTokenKey);
      await _sessionBox!.delete(lastLoginKey);
      await _sessionBox!.delete(rememberMeKey);
      print('✅ Session cleared');
    } catch (e) {
      print('❌ Error clearing session: $e');
    }
  }

  /// mengambil info sesi saat ini
  static Map<String, dynamic> getSessionInfo() {
    return {
      'username': _sessionBox!.get(currentUserKey),
      'lastLogin': _sessionBox!.get(lastLoginKey),
      'rememberMe': _sessionBox!.get(rememberMeKey, defaultValue: false),
      'isActive': isLoggedIn(),
    };
  }

  /// Generate session token sederhana
  static String _generateSessionToken(String username) {
    // Menggabungkan username dengan secret aplikasi untuk token dasar
    final secret = 'pokemon_battle_secret_2024';
    final data = '$username:$secret';
    return data.hashCode.toString();
  }

  /// memperbarui session
  static Future<void> refreshSession() async {
    try {
      if (isLoggedIn()) {
        await _sessionBox!.put(lastLoginKey, DateTime.now().toIso8601String());
        print('✅ Session refreshed');
      }
    } catch (e) {
      print('❌ Error refreshing session: $e');
    }
  }

  /// mengecek apakah sesi akan segera berakhir
  static bool isSessionExpiringSoon() {
    try {
      final lastLoginStr = _sessionBox!.get(lastLoginKey);
      final rememberMe = _sessionBox!.get(rememberMeKey, defaultValue: false);

      if (lastLoginStr == null) return false;

      final lastLogin = DateTime.parse(lastLoginStr);
      final now = DateTime.now();
      final difference = now.difference(lastLogin);

      final maxDuration = rememberMe ? Duration(days: 30) : Duration(days: 7);
      final remainingDuration = maxDuration - difference;

      return remainingDuration.inHours < 24;
    } catch (e) {
      return false;
    }
  }

  /// mengambil sisa waktu session
  static Duration? getRemainingSessionTime() {
    try {
      final lastLoginStr = _sessionBox!.get(lastLoginKey);
      final rememberMe = _sessionBox!.get(rememberMeKey, defaultValue: false);

      if (lastLoginStr == null) return null;

      final lastLogin = DateTime.parse(lastLoginStr);
      final now = DateTime.now();
      final difference = now.difference(lastLogin);

      final maxDuration = rememberMe ? Duration(days: 30) : Duration(days: 7);
      final remaining = maxDuration - difference;

      return remaining.isNegative ? Duration.zero : remaining;
    } catch (e) {
      return null;
    }
  }

  /// menutup box session
  static Future<void> close() async {
    await _sessionBox?.close();
  }
}
