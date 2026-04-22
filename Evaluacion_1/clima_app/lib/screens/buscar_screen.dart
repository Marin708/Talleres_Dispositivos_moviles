import 'package:flutter/material.dart';
import '../services/clima_service.dart';
import 'detalle_clima_screen.dart';

class BuscarScreen extends StatefulWidget {
  const BuscarScreen({super.key});

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  final TextEditingController _controller = TextEditingController();
  final ClimaService _service = ClimaService();

  void _buscar() async {
    try {
      final clima = await _service.obtenerClima(_controller.text);
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(builder: (c) => DetalleClimaScreen(clima: clima)));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ciudad no encontrada')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar Ciudad')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _controller,
              decoration: const InputDecoration(labelText: 'Nombre de la ciudad', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _buscar, child: const Text('Ver Clima')),
          ],
        ),
      ),
    );
  }
}