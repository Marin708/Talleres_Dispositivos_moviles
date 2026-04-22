import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/clima.dart';

class ClimaService {
  // Tu llave ya integrada
  final String apiKey = '74860ee4bb36e10ff4ce8850bae0fc83'; 

  Future<Clima> obtenerClima(String ciudad) async {
    // Es vital que la ciudad vaya limpia de espacios
    final ciudadLimpia = ciudad.trim();
    
    // Agregamos &units=metric para que dé grados Celsius y &lang=es para español
    final url = 'https://api.openweathermap.org/data/2.5/weather?q=$ciudadLimpia&appid=$apiKey&units=metric&lang=es';
    
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        return Clima.fromJson(jsonDecode(response.body));
      } else if (response.statusCode == 401) {
        throw Exception('Tu llave API aún no está activa. Espera unos minutos.');
      } else {
        throw Exception('No se encontró la ciudad: $ciudadLimpia');
      }
    } catch (e) {
      throw Exception('Error de conexión o de ciudad');
    }
  }
}