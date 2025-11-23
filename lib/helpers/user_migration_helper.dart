import 'package:hive/hive.dart';
import '../models/user_model.dart';

class UserMigrationHelper {
  /// Migrasi data user lama ke format baru
  static Future<void> migrateUsers() async {
    try {
      final userBox = Hive.box<User>('users');

      if (userBox.isEmpty) {
        print('No users to migrate');
        return;
      }

      print('Starting user migration...');
      int migratedCount = 0;

      for (var user in userBox.values) {
        bool needsSave = false;

        // Jika user belum memiliki pokeCoins, beri mereka 100 sebagai starter bonus
        if (user.pokeCoins == 0 && user.totalBattles > 0) {
          user.pokeCoins = 100;
          needsSave = true;
          print('Migrated ${user.username}: Added 100 starter PokéCoins');
        }

        // mengatur region default jika kosong
        if (user.region.isEmpty) {
          user.region = 'kanto';
          needsSave = true;
          print('Migrated ${user.username}: Set default region to Kanto');
        }

        if (needsSave) {
          await user.save();
          migratedCount++;
        }
      }

      print('Migration complete: $migratedCount users migrated');
    } catch (e) {
      print('Error during user migration: $e');
    }
  }

  static Future<void> giveWelcomeBonus() async {
    try {
      final userBox = Hive.box<User>('users');

      for (var user in userBox.values) {
        user.addPokeCoins(500);
        print('Gave 500 PokéCoins welcome bonus to ${user.username}');
      }

      print('Welcome bonus distributed to ${userBox.length} users');
    } catch (e) {
      print('Error giving welcome bonus: $e');
    }
  }
}
