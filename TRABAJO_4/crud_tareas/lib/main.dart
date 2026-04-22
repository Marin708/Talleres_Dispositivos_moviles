import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const TareasApp());
}

// ─── Modelo ───────────────────────────────────────────────────────────────────

enum Etiqueta { trabajo, personal, urgente, otro }

extension EtiquetaExt on Etiqueta {
  String get nombre {
    switch (this) {
      case Etiqueta.trabajo:
        return 'Trabajo';
      case Etiqueta.personal:
        return 'Personal';
      case Etiqueta.urgente:
        return 'Urgente';
      case Etiqueta.otro:
        return 'Otro';
    }
  }

  Color get bgColor {
    switch (this) {
      case Etiqueta.trabajo:
        return const Color(0xFFDBEAFE);
      case Etiqueta.personal:
        return const Color(0xFFEDE9FE);
      case Etiqueta.urgente:
        return const Color(0xFFFEE2E2);
      case Etiqueta.otro:
        return const Color(0xFFF3F4F6);
    }
  }

  Color get textColor {
    switch (this) {
      case Etiqueta.trabajo:
        return const Color(0xFF1E3A8A);
      case Etiqueta.personal:
        return const Color(0xFF3B0764);
      case Etiqueta.urgente:
        return const Color(0xFF7F1D1D);
      case Etiqueta.otro:
        return const Color(0xFF374151);
    }
  }
}

class Tarea {
  final int id;
  String texto;
  Etiqueta etiqueta;
  bool completada;

  Tarea({
    required this.id,
    required this.texto,
    required this.etiqueta,
    this.completada = false,
  });
}

// ─── Filtros ──────────────────────────────────────────────────────────────────

enum Filtro { todas, pendientes, completadas }

extension FiltroExt on Filtro {
  String get label {
    switch (this) {
      case Filtro.todas:
        return 'Todas';
      case Filtro.pendientes:
        return 'Pendientes';
      case Filtro.completadas:
        return 'Completadas';
    }
  }
}

// ─── App ──────────────────────────────────────────────────────────────────────

class TareasApp extends StatelessWidget {
  const TareasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mis Tareas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A1A1A),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F3),
        fontFamily: 'Roboto',
      ),
      home: const TareasScreen(),
    );
  }
}

// ─── Pantalla principal ───────────────────────────────────────────────────────

class TareasScreen extends StatefulWidget {
  const TareasScreen({super.key});

  @override
  State<TareasScreen> createState() => _TareasScreenState();
}

class _TareasScreenState extends State<TareasScreen> {
  int _nextId = 4;
  Filtro _filtro = Filtro.todas;
  final TextEditingController _inputController = TextEditingController();
  Etiqueta _etiquetaSeleccionada = Etiqueta.otro;
  int? _editandoId;
  final Map<int, TextEditingController> _editControllers = {};
  final FocusNode _inputFocus = FocusNode();

  final List<Tarea> _tareas = [
    Tarea(id: 1, texto: 'Revisar el correo del cliente', etiqueta: Etiqueta.trabajo),
    Tarea(id: 2, texto: 'Comprar frutas y verduras', etiqueta: Etiqueta.personal),
    Tarea(id: 3, texto: 'Entregar informe trimestral', etiqueta: Etiqueta.urgente),
  ];

  List<Tarea> get _tareasFiltradas {
    switch (_filtro) {
      case Filtro.todas:
        return _tareas;
      case Filtro.pendientes:
        return _tareas.where((t) => !t.completada).toList();
      case Filtro.completadas:
        return _tareas.where((t) => t.completada).toList();
    }
  }

  int get _pendientes => _tareas.where((t) => !t.completada).length;

  // CREATE
  void _agregarTarea() {
    final texto = _inputController.text.trim();
    if (texto.isEmpty) {
      _inputFocus.requestFocus();
      return;
    }
    setState(() {
      _tareas.insert(
        0,
        Tarea(id: _nextId++, texto: texto, etiqueta: _etiquetaSeleccionada),
      );
      _inputController.clear();
    });
    _inputFocus.requestFocus();
  }

  // UPDATE — completar
  void _toggleCompletada(int id) {
    setState(() {
      final t = _tareas.firstWhere((t) => t.id == id);
      t.completada = !t.completada;
    });
  }

  // DELETE
  void _eliminarTarea(int id) {
    setState(() {
      _tareas.removeWhere((t) => t.id == id);
      if (_editandoId == id) _editandoId = null;
      _editControllers.remove(id);
    });
  }

  // UPDATE — editar texto
  void _iniciarEdicion(int id, String textoActual) {
    final ctrl = TextEditingController(text: textoActual);
    ctrl.selection = TextSelection.collapsed(offset: textoActual.length);
    setState(() {
      _editControllers[id] = ctrl;
      _editandoId = id;
    });
  }

  void _guardarEdicion(int id) {
    final ctrl = _editControllers[id];
    if (ctrl == null) return;
    final val = ctrl.text.trim();
    setState(() {
      if (val.isNotEmpty) {
        final t = _tareas.firstWhere((t) => t.id == id);
        t.texto = val;
      }
      _editandoId = null;
      _editControllers.remove(id);
    });
  }

  void _cancelarEdicion() {
    setState(() {
      _editandoId = null;
      _editControllers.clear();
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _inputFocus.dispose();
    for (final c in _editControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildFormulario(),
                  const SizedBox(height: 16),
                  _buildFiltros(),
                  const SizedBox(height: 12),
                  Expanded(child: _buildLista()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ──────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    final p = _pendientes;
    final label = p == 1 ? '1 pendiente' : '$p pendientes';
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Mis tareas',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1A1A1A),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFE8E8E4),
            border: Border.all(color: const Color(0xFFD4D4CC)),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
          ),
        ),
      ],
    );
  }

  // ── Formulario agregar ───────────────────────────────────────────────────────

  Widget _buildFormulario() {
    return Row(
      children: [
        // Input texto
        Expanded(
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (e) {
              if (e is KeyDownEvent &&
                  e.logicalKey == LogicalKeyboardKey.enter) {
                _agregarTarea();
              }
            },
            child: TextField(
              controller: _inputController,
              focusNode: _inputFocus,
              maxLength: 120,
              decoration: InputDecoration(
                hintText: 'Nueva tarea...',
                hintStyle: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 14),
                filled: true,
                fillColor: Colors.white,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                counterText: '',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFFCCCCCC)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF888888), width: 1.5),
                ),
              ),
              style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
              onSubmitted: (_) => _agregarTarea(),
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Selector etiqueta
        _buildSelectorEtiqueta(),
        const SizedBox(width: 8),
        // Botón agregar
        SizedBox(
          height: 38,
          child: ElevatedButton(
            onPressed: _agregarTarea,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1A1A1A),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              elevation: 0,
            ),
            child: const Text('+ Agregar'),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectorEtiqueta() {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFCCCCCC)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Etiqueta>(
          value: _etiquetaSeleccionada,
          style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A)),
          icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: Color(0xFF888888)),
          items: Etiqueta.values.map((e) {
            return DropdownMenuItem(
              value: e,
              child: Text(e.nombre),
            );
          }).toList(),
          onChanged: (val) {
            if (val != null) setState(() => _etiquetaSeleccionada = val);
          },
        ),
      ),
    );
  }

  // ── Filtros ──────────────────────────────────────────────────────────────────

  Widget _buildFiltros() {
    return Row(
      children: Filtro.values.map((f) {
        final activo = _filtro == f;
        return Padding(
          padding: const EdgeInsets.only(right: 6),
          child: GestureDetector(
            onTap: () => setState(() => _filtro = f),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: activo ? const Color(0xFF1A1A1A) : Colors.transparent,
                border: Border.all(
                  color: activo ? const Color(0xFF1A1A1A) : const Color(0xFFDDDDDD),
                ),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                f.label,
                style: TextStyle(
                  fontSize: 12,
                  color: activo ? Colors.white : const Color(0xFF666666),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // ── Lista ────────────────────────────────────────────────────────────────────

  Widget _buildLista() {
    final tareas = _tareasFiltradas;
    if (tareas.isEmpty) {
      return const Center(
        child: Text(
          'No hay tareas aquí',
          style: TextStyle(fontSize: 14, color: Color(0xFFAAAAAA)),
        ),
      );
    }
    return ListView.separated(
      itemCount: tareas.length,
      separatorBuilder: (_, __) => const SizedBox(height: 6),
      itemBuilder: (_, i) => _buildTarjetaTarea(tareas[i]),
    );
  }

  Widget _buildTarjetaTarea(Tarea tarea) {
    final editando = _editandoId == tarea.id;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E5E2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            // Check button
            GestureDetector(
              onTap: () => _toggleCompletada(tarea.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tarea.completada
                      ? const Color(0xFF1A1A1A)
                      : Colors.transparent,
                  border: Border.all(
                    color: tarea.completada
                        ? const Color(0xFF1A1A1A)
                        : const Color(0xFFCCCCCC),
                    width: 2,
                  ),
                ),
                child: tarea.completada
                    ? const Icon(Icons.check, size: 13, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            // Texto o input de edición
            Expanded(
              child: editando
                  ? _buildInputEdicion(tarea)
                  : Text(
                      tarea.texto,
                      style: TextStyle(
                        fontSize: 14,
                        color: tarea.completada
                            ? const Color(0xFFAAAAAA)
                            : const Color(0xFF1A1A1A),
                        decoration: tarea.completada
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
            ),
            const SizedBox(width: 8),
            // Etiqueta
            _buildChipEtiqueta(tarea.etiqueta),
            const SizedBox(width: 6),
            // Acciones
            if (!editando)
              _buildIconBtn(
                icon: Icons.edit_outlined,
                onTap: () => _iniciarEdicion(tarea.id, tarea.texto),
                tooltip: 'Editar',
              ),
            _buildIconBtn(
              icon: Icons.close,
              onTap: () => _eliminarTarea(tarea.id),
              tooltip: 'Eliminar',
              isDelete: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputEdicion(Tarea tarea) {
    final ctrl = _editControllers[tarea.id]!;
    return KeyboardListener(
      focusNode: FocusNode(),
      onKeyEvent: (e) {
        if (e is KeyDownEvent) {
          if (e.logicalKey == LogicalKeyboardKey.enter) {
            _guardarEdicion(tarea.id);
          } else if (e.logicalKey == LogicalKeyboardKey.escape) {
            _cancelarEdicion();
          }
        }
      },
      child: TextField(
        controller: ctrl,
        autofocus: true,
        onSubmitted: (_) => _guardarEdicion(tarea.id),
        onEditingComplete: () => _guardarEdicion(tarea.id),
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.only(bottom: 2),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFAAAAAA)),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFAAAAAA)),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF1A1A1A)),
          ),
        ),
      ),
    );
  }

  Widget _buildChipEtiqueta(Etiqueta e) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: e.bgColor,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        e.nombre,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: e.textColor,
        ),
      ),
    );
  }

  Widget _buildIconBtn({
    required IconData icon,
    required VoidCallback onTap,
    required String tooltip,
    bool isDelete = false,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: isDelete ? const Color(0xFF991B1B) : const Color(0xFF888888),
          ),
        ),
      ),
    );
  }
}
