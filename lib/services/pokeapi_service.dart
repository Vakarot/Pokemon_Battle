import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_model.dart';

class PokeApiService {
  static const String baseUrl = 'https://pokeapi.co/api/v2';
  static const int gen1MaxId = 151;

  // mengambil data Pokemon berdasarkan ID
  Future<Pokemon?> fetchPokemon(int id) async {
    if (id < 1 || id > gen1MaxId) return null;

    try {
      final response = await http
          .get(Uri.parse('$baseUrl/pokemon/$id'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _parsePokemon(data);
      }
    } catch (e) {
      print('Error fetching Pokemon $id: $e');
    }
    return null;
  }

  // mengambil daftar Pokemon Gen 1 dalam rentang ID tertentu
  Future<List<Pokemon>> fetchGen1Pokemon({int start = 1, int end = 151}) async {
    List<Pokemon> pokemonList = [];

    for (int i = start; i <= end; i++) {
      final pokemon = await fetchPokemon(i);
      if (pokemon != null) {
        pokemonList.add(pokemon);
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    return pokemonList;
  }

  // mengambil Pokemon Gen 1 secara acak
  Future<Pokemon?> fetchRandomGen1Pokemon() async {
    final random = (DateTime.now().millisecondsSinceEpoch % gen1MaxId) + 1;
    return await fetchPokemon(random);
  }

  Pokemon _parsePokemon(Map<String, dynamic> data) {
    final stats = data['stats'] as List;
    final hp = _getStat(stats, 'hp');
    final attack = _getStat(stats, 'attack');
    final defense = _getStat(stats, 'defense');
    final speed = _getStat(stats, 'speed');

    final types =
        (data['types'] as List)
            .map((t) => t['type']['name'] as String)
            .toList();

    String spriteUrl =
        data['sprites']['other']?['official-artwork']?['front_default'] ??
        data['sprites']['front_default'] ??
        '';

    return Pokemon(
      id: data['id'],
      name: data['name'],
      spriteUrl: spriteUrl,
      types: types,
      hp: hp,
      attack: attack,
      defense: defense,
      speed: speed,
    );
  }

  int _getStat(List stats, String statName) {
    try {
      final stat = stats.firstWhere(
        (s) => s['stat']['name'] == statName,
        orElse: () => {'base_stat': 50},
      );
      return stat['base_stat'] as int;
    } catch (e) {
      return 50;
    }
  }
}
