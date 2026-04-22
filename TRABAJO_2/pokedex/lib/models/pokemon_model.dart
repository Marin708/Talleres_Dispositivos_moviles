class PokemonModel {
  final int id;
  final String name;
  final List<String> types;
  final double height; // metros
  final double weight; // kg
  final int? baseExperience;
  final List<PokemonAbility> abilities;
  final List<PokemonStat> stats;
  final List<String> moves;
  final String imageNormal;
  final String imageShiny;
  final String speciesUrl;

  PokemonModel({
    required this.id,
    required this.name,
    required this.types,
    required this.height,
    required this.weight,
    this.baseExperience,
    required this.abilities,
    required this.stats,
    required this.moves,
    required this.imageNormal,
    required this.imageShiny,
    required this.speciesUrl,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    final artwork = json['sprites']['other']['official-artwork'];
    final normal = artwork?['front_default'] ??
        json['sprites']['front_default'] ??
        '';
    final shiny = artwork?['front_shiny'] ??
        json['sprites']['front_shiny'] ??
        normal;

    return PokemonModel(
      id: json['id'],
      name: json['name'],
      types: (json['types'] as List)
          .map((t) => t['type']['name'] as String)
          .toList(),
      height: (json['height'] as int) / 10,
      weight: (json['weight'] as int) / 10,
      baseExperience: json['base_experience'],
      abilities: (json['abilities'] as List)
          .map((a) => PokemonAbility(
                name: a['ability']['name'],
                isHidden: a['is_hidden'],
              ))
          .toList(),
      stats: (json['stats'] as List)
          .map((s) => PokemonStat(
                name: s['stat']['name'],
                value: s['base_stat'],
              ))
          .toList(),
      moves: (json['moves'] as List)
          .map((m) => m['move']['name'] as String)
          .toList(),
      imageNormal: normal,
      imageShiny: shiny,
      speciesUrl: json['species']['url'],
    );
  }

  int get statTotal => stats.fold(0, (sum, s) => sum + s.value);
}

class PokemonAbility {
  final String name;
  final bool isHidden;
  PokemonAbility({required this.name, required this.isHidden});
}

class PokemonStat {
  final String name;
  final int value;
  PokemonStat({required this.name, required this.value});
}

class EvolutionPokemon {
  final String name;
  final int id;
  final String image;
  EvolutionPokemon({required this.name, required this.id, required this.image});
}
