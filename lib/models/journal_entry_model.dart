import 'package:hive/hive.dart';

part 'journal_entry_model.g.dart';

@HiveType(typeId: 2)
class JournalEntry extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String username;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final String title;

  @HiveField(4)
  final String content;

  @HiveField(5)
  final String category;

  @HiveField(6)
  final String? pokemonName;

  @HiveField(7)
  final int? pokemonId;

  @HiveField(8)
  final String mood;

  JournalEntry({
    required this.id,
    required this.username,
    required this.date,
    required this.title,
    required this.content,
    required this.category,
    this.pokemonName,
    this.pokemonId,
    this.mood = 'happy',
  });
}

// Categories untuk journal
class JournalCategory {
  static const String battle = 'battle';
  static const String capture = 'capture';
  static const String evolution = 'evolution';
  static const String reflection = 'reflection';
  static const String journey = 'journey';

  static List<String> getAll() {
    return [battle, capture, evolution, reflection, journey];
  }

  static String getIcon(String category) {
    switch (category) {
      case 'battle':
        return '⚔️';
      case 'capture':
        return '⚡';
      case 'evolution':
        return '🌟';
      case 'reflection':
        return '📚';
      case 'journey':
        return '🗺️';
      default:
        return '📝';
    }
  }

  static String getDescription(String category) {
    switch (category) {
      case 'battle':
        return 'Catatan pertempuran';
      case 'capture':
        return 'Pokemon yang didapat';
      case 'evolution':
        return 'Perkembangan & evolusi';
      case 'reflection':
        return 'Refleksi pembelajaran';
      case 'journey':
        return 'Perjalanan trainer';
      default:
        return 'Catatan umum';
    }
  }
}
