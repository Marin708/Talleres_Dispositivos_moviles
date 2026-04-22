import 'package:flutter/material.dart';
import '../models/clima.dart';

class DetalleClimaScreen extends StatelessWidget {
  final Clima clima;
  const DetalleClimaScreen({super.key, required this.clima});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(clima.ciudad)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.network('https://openweathermap.org/img/wn/${clima.icono}@2x.png'),
            Text('${clima.temperatura}°C', style: const TextStyle(fontSize: 50, fontWeight: FontWeight.bold)),
            Text(clima.descripcion.toUpperCase(), style: const TextStyle(fontSize: 20, color: Colors.grey)),
            const SizedBox(height: 20),
            Text('Humedad: ${clima.humedad}%'),
          ],
        ),
      ),
    );
  }
}