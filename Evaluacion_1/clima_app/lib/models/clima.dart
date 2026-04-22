class Clima {
  final String ciudad;
  final double temperatura;
  final String descripcion;
  final int humedad;
  final String icono;

  Clima({
    required this.ciudad,
    required this.temperatura,
    required this.descripcion,
    required this.humedad,
    required this.icono,
  });

  factory Clima.fromJson(Map<String, dynamic> json) {
    return Clima(
      ciudad: json['name'] ?? 'Desconocido',
      temperatura: (json['main']['temp'] as num).toDouble(),
      descripcion: json['weather'][0]['description'] ?? '',
      humedad: json['main']['humidity'] ?? 0,
      icono: json['weather'][0]['icon'] ?? '01d',
    );
  }
}