import 'package:crypto/crypto.dart';
import 'dart:convert';

class EncryptionService {
  // Hash password menggunakan SHA-256
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final hash = sha256.convert(bytes);
    return hash.toString();
  }

  // Verify password
  static bool verifyPassword(String password, String hashedPassword) {
    final hashInput = hashPassword(password);
    return hashInput == hashedPassword;
  }

  // Generate salt (untuk keamanan lebih)
  static String generateSalt() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
    return hashPassword(timestamp);
  }

  // Hash dengan salt
  static String hashPasswordWithSalt(String password, String salt) {
    return hashPassword(password + salt);
  }
}