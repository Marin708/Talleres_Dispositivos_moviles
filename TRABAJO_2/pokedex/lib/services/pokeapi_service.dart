import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon_model.dart';

class PokeApiService {
  static const _base = 'https://pokeapi.co/api/v2';

  Future<PokemonModel> fetchPokemon(String query) async {
    final res = await http.get(Uri.parse('$_base/pokemon/${query.toLowerCase().trim()}'));
    if (res.statusCode != 200) throw Exception('Pokémon no encontrado');
    return PokemonModel.fromJson(jsonDecode(res.body));
  }

  Future<List<EvolutionPokemon>> fetchEvolutionChain(String speciesUrl) async {
    final spRes = await http.get(Uri.parse(speciesUrl));
    if (spRes.statusCode != 200) throw Exception('Error species');
    final spData = jsonDecode(spRes.body);

    final evoRes = await http.get(Uri.parse(spData['evolution_chain']['url']));
    if (evoRes.statusCode != 200) throw Exception('Error evolution');
    final evoData = jsonDecode(evoRes.body);

    // Recorre la cadena evolutiva
    final chain = <String>[];
    var cur = evoData['chain'];
    while (cur != null) {
      chain.add(cur['species']['name'] as String);
      final next = cur['evolves_to'] as List;
      cur = next.isNotEmpty ? next[0] : null;
    }

    // Busca los detalles de cada Pokémon de la cadena
    final results = await Future.wait(
      chain.map((name) async {
        try {
          final r = await http.get(Uri.parse('$_base/pokemon/$name'));
          if (r.statusCode != 200) throw Exception();
          final d = jsonDecode(r.body);
          final artwork = d['sprites']['other']['official-artwork'];
          final img = artwork?['front_default'] ?? d['sprites']['front_default'] ?? '';
          return EvolutionPokemon(name: name, id: d['id'], image: img);
        } catch (_) {
          return EvolutionPokemon(name: name, id: 0, image: '');
        }
      }),
    );

    return results;
  }
}
