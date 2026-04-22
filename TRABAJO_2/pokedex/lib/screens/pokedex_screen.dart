import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pokemon_model.dart';
import '../services/pokeapi_service.dart';
import '../widgets/pokemon_card.dart';

class PokedexScreen extends StatefulWidget {
  const PokedexScreen({super.key});

  @override
  State<PokedexScreen> createState() => _PokedexScreenState();
}

class _PokedexScreenState extends State<PokedexScreen> {
  final _service = PokeApiService();
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();

  List<String> _recent = [];
  PokemonModel? _pokemon;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadRecent();
    _search('pikachu');
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _recent = prefs.getStringList('pkdx-recent') ?? [];
    });
  }

  Future<void> _saveRecent(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final updated = [name, ..._recent.where((r) => r != name)].take(8).toList();
    await prefs.setStringList('pkdx-recent', updated);
    setState(() => _recent = updated);
  }

  Future<void> _search(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return;
    _searchCtrl.text = q;
    setState(() {
      _loading = true;
      _error = null;
      _pokemon = null;
    });
    try {
      final data = await _service.fetchPokemon(q);
      await _saveRecent(data.name);
      setState(() {
        _pokemon = data;
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = q;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Fondo con gradientes
          _buildBackground(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 32, 20, 80),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildHeader(),
                          const SizedBox(height: 28),
                          _buildSearchBar(),
                          const SizedBox(height: 16),
                          _buildRecentChips(),
                          const SizedBox(height: 24),
                          _buildContent(),
                        ]),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Fondo ──────────────────────────────────────────────────────────────────

  Widget _buildBackground() {
    return Positioned.fill(
      child: CustomPaint(painter: _BgPainter()),
    );
  }

  // ── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Poké',
                style: GoogleFonts.pressStart2p(
                  fontSize: 26,
                  color: Colors.white,
                  shadows: [
                    const Shadow(color: Color(0xFFE63946), offset: Offset(3, 3)),
                    Shadow(
                      color: const Color(0xFFE63946).withOpacity(0.25),
                      offset: const Offset(6, 6),
                    ),
                  ],
                ),
              ),
              TextSpan(
                text: 'DEX',
                style: GoogleFonts.pressStart2p(
                  fontSize: 26,
                  color: const Color(0xFFE63946),
                  shadows: [
                    const Shadow(color: Color(0xFFE63946), offset: Offset(3, 3)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Busca cualquier Pokémon por nombre o número',
          style: GoogleFonts.nunito(
            fontSize: 13,
            color: const Color(0xFF8888AA),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  // ── Barra de búsqueda ──────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchCtrl,
                focusNode: _searchFocus,
                style: GoogleFonts.nunito(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'ej: pikachu, charizard, 25...',
                  hintStyle: GoogleFonts.nunito(
                    color: const Color(0xFF8888AA),
                    fontSize: 15,
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1A1A2E),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.12),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(99),
                    borderSide: const BorderSide(
                      color: Color(0xFFE63946),
                      width: 1.5,
                    ),
                  ),
                ),
                onSubmitted: _search,
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _search(_searchCtrl.text),
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFFE63946),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.play_arrow, color: Colors.white, size: 22),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Chips recientes ────────────────────────────────────────────────────────

  Widget _buildRecentChips() {
    if (_recent.isEmpty) return const SizedBox.shrink();
    return Center(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: _recent.map((name) {
          return GestureDetector(
            onTap: () => _search(name),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A2E),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withOpacity(0.12)),
              ),
              child: Text(
                name,
                style: GoogleFonts.nunito(
                  fontSize: 11,
                  color: const Color(0xFF8888AA),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Contenido principal ────────────────────────────────────────────────────

  Widget _buildContent() {
    if (_loading) return _buildLoader();
    if (_error != null) return _buildError(_error!);
    if (_pokemon != null) {
      return PokemonCard(
        pokemon: _pokemon!,
        service: _service,
        onSearchPokemon: _search,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildLoader() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 64),
      child: Column(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: CircularProgressIndicator(
              color: const Color(0xFFE63946),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Cargando...',
            style: GoogleFonts.pressStart2p(
              fontSize: 9,
              color: const Color(0xFF8888AA),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(String query) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Text('😵', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(
            '¡No encontrado!',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFFE63946),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No existe un Pokémon llamado "$query".\nIntenta con otro nombre o número.',
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(
              fontSize: 13,
              color: const Color(0xFF8888AA),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Painter del fondo ──────────────────────────────────────────────────────────

class _BgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintRed = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE63946).withOpacity(0.08),
          Colors.transparent,
        ],
        stops: const [0, 1],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.2, size.height * 0.2),
        radius: size.width * 0.5,
      ));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintRed);

    final paintBlue = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF4FC3F7).withOpacity(0.06),
          Colors.transparent,
        ],
        stops: const [0, 1],
      ).createShader(Rect.fromCircle(
        center: Offset(size.width * 0.8, size.height * 0.8),
        radius: size.width * 0.5,
      ));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paintBlue);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
