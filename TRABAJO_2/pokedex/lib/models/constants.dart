import 'package:flutter/material.dart';

const Map<String, Color> typeColors = {
  'fire':     Color(0xFFFF6B35),
  'water':    Color(0xFF4FC3F7),
  'grass':    Color(0xFF66BB6A),
  'electric': Color(0xFFFFD54F),
  'psychic':  Color(0xFFF06292),
  'ice':      Color(0xFF80DEEA),
  'dragon':   Color(0xFF7E57C2),
  'dark':     Color(0xFF546E7A),
  'fairy':    Color(0xFFF48FB1),
  'fighting': Color(0xFFE57373),
  'flying':   Color(0xFF90CAF9),
  'poison':   Color(0xFFAB47BC),
  'ground':   Color(0xFFD4A574),
  'rock':     Color(0xFFA1887F),
  'bug':      Color(0xFFAED581),
  'ghost':    Color(0xFF7986CB),
  'steel':    Color(0xFFB0BEC5),
  'normal':   Color(0xFFBCAAA4),
};

const Map<String, Color> statColors = {
  'hp':               Color(0xFFFF6B6B),
  'attack':           Color(0xFFFFD93D),
  'defense':          Color(0xFF6BCB77),
  'special-attack':   Color(0xFF4D96FF),
  'special-defense':  Color(0xFFC77DFF),
  'speed':            Color(0xFFFF9F1C),
};

const Map<String, String> statNames = {
  'hp':               'HP',
  'attack':           'Ataque',
  'defense':          'Defensa',
  'special-attack':   'Sp.Atk',
  'special-defense':  'Sp.Def',
  'speed':            'Velocidad',
};

Color typeColor(String type) => typeColors[type] ?? const Color(0xFF888888);
Color statColor(String stat) => statColors[stat] ?? const Color(0xFFAAAAAA);
String statName(String stat) => statNames[stat] ?? stat;
