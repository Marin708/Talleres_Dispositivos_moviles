import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pokemon_model.dart';
import '../models/constants.dart';
import '../services/pokeapi_service.dart';
import 'stat_bar.dart';

enum _Tab { stats, info, moves, evo }

class PokemonCard extends StatefulWidget {
  final PokemonModel pokemon;
  final PokeApiService service;
  final void Function(String) onSearchPokemon;

  const PokemonCard({
    super.key,
    required this.pokemon,
    required this.service,
    required this.onSearchPokemon,
  });

  @override
  State<PokemonCard> createState() => _PokemonCardState();
}

class _PokemonCardState extends State<PokemonCard>
    with SingleTickerProviderStateMixin {
  _Tab _tab = _Tab.stats;
  bool _shiny = false;
  List<EvolutionPokemon>? _evoChain;
  bool _evoLoading = false;
  String? _evoError;
  late AnimationController _floatCtrl;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3500),
    )..repeat(reverse: true);
    _floatAnim = Tween<double>(begin: 0, end: -10).animate(
      CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(PokemonCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pokemon.id != widget.pokemon.id) {
      _tab = _Tab.stats;
      _shiny = false;
      _evoChain = null;
      _evoError = null;
    }
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadEvo() async {
    if (_evoChain != null) return;
    setState(() {
      _evoLoading = true;
      _evoError = null;
    });
    try {
      final chain = await widget.service.fetchEvolutionChain(widget.pokemon.speciesUrl);
      setState(() {
        _evoChain = chain;
        _evoLoading = false;
      });
    } catch (_) {
      setState(() {
        _evoError = 'No se pudo cargar la cadena evolutiva.';
        _evoLoading = false;
      });
    }
  }

  Color get _primaryColor => typeColor(widget.pokemon.types.first);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _buildHero(),
          _buildBody(),
        ],
      ),
    );
  }

  // ── Hero (imagen + nombre + tipos) ────────────────────────────────────────

  Widget _buildHero() {
    final p = widget.pokemon;
    final imgUrl = _shiny ? p.imageShiny : p.imageNormal;

    return Stack(
      children: [
        // Fondo de color del tipo
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  _primaryColor.withOpacity(0.18),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Pokeball decorativa
        Positioned(
          right: -40,
          top: -40,
          child: Opacity(
            opacity: 0.04,
            child: _PokeballSvg(size: 220),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
          child: Column(
            children: [
              // Número
              Text(
                '#${p.id.toString().padLeft(3, '0')}',
                style: GoogleFonts.pressStart2p(
                  fontSize: 10,
                  color: const Color(0xFF8888AA),
                ),
              ),
              const SizedBox(height: 4),
              // Imagen flotante
              AnimatedBuilder(
                animation: _floatAnim,
                builder: (_, child) => Transform.translate(
                  offset: Offset(0, _floatAnim.value),
                  child: child,
                ),
                child: SizedBox(
                  width: 148,
                  height: 148,
                  child: imgUrl.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: imgUrl,
                          fit: BoxFit.contain,
                          placeholder: (_, __) => const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFE63946),
                              strokeWidth: 2,
                            ),
                          ),
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.catching_pokemon, size: 80, color: Colors.white24),
                        )
                      : const Icon(Icons.catching_pokemon, size: 80, color: Colors.white24),
                ),
              ),
              const SizedBox(height: 8),
              // Nombre
              Text(
                p.name,
                style: GoogleFonts.nunito(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              // Tipos
              Wrap(
                spacing: 8,
                children: p.types.map((t) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: typeColor(t),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      t.toUpperCase(),
                      style: GoogleFonts.nunito(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              // Botón shiny
              GestureDetector(
                onTap: () => setState(() => _shiny = !_shiny),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(
                      color: const Color(0xFFFFD700).withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    _shiny ? '🌟 Ver normal' : '✨ Ver shiny',
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFFFD700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Body (tabs + contenido) ───────────────────────────────────────────────

  Widget _buildBody() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        children: [
          _buildTabs(),
          const SizedBox(height: 20),
          _buildTabContent(),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    const tabs = [
      (_Tab.stats, 'Estadísticas'),
      (_Tab.info, 'Info'),
      (_Tab.moves, 'Movimientos'),
      (_Tab.evo, 'Evolución'),
    ];
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: Row(
        children: tabs.map((entry) {
          final tab = entry.$1;
          final label = entry.$2;
          final active = _tab == tab;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _tab = tab);
                if (tab == _Tab.evo) _loadEvo();
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: active
                          ? const Color(0xFFE63946)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active
                        ? const Color(0xFFE63946)
                        : const Color(0xFF8888AA),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_tab) {
      case _Tab.stats:
        return _buildStats();
      case _Tab.info:
        return _buildInfo();
      case _Tab.moves:
        return _buildMoves();
      case _Tab.evo:
        return _buildEvo();
    }
  }

  // ── Estadísticas ──────────────────────────────────────────────────────────

  Widget _buildStats() {
    final p = widget.pokemon;
    return Column(
      children: [
        ...p.stats.map((s) => StatBar(stat: s)),
        const SizedBox(height: 12),
        Divider(color: Colors.white.withOpacity(0.06)),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'TOTAL',
              style: GoogleFonts.nunito(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF8888AA),
                letterSpacing: 1,
              ),
            ),
            Text(
              '${p.statTotal}',
              style: GoogleFonts.nunito(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── Info ──────────────────────────────────────────────────────────────────

  Widget _buildInfo() {
    final p = widget.pokemon;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _infoCard('Altura', '${p.height.toStringAsFixed(1)} m'),
            _infoCard('Peso', '${p.weight.toStringAsFixed(1)} kg'),
            _infoCard('Exp. Base', '${p.baseExperience ?? '—'}'),
            _infoCard('N.° Pokédex', '#${p.id}'),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'HABILIDADES',
          style: GoogleFonts.nunito(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF8888AA),
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: p.abilities.map((a) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: a.isHidden
                      ? const Color(0xFFE63946).withOpacity(0.4)
                      : Colors.white.withOpacity(0.08),
                ),
              ),
              child: Text(
                '${a.name}${a.isHidden ? ' ★' : ''}',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: a.isHidden
                      ? const Color(0xFFE63946)
                      : Colors.white,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _infoCard(String label, String value) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.nunito(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF8888AA),
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.nunito(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ── Movimientos ───────────────────────────────────────────────────────────

  Widget _buildMoves() {
    final moves = widget.pokemon.moves.take(48).toList();
    final extra = widget.pokemon.moves.length - 48;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: moves.map((m) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF16213E),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: Text(
                m,
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            );
          }).toList(),
        ),
        if (extra > 0) ...[
          const SizedBox(height: 10),
          Text(
            '...y $extra movimientos más',
            style: GoogleFonts.nunito(
              fontSize: 12,
              color: const Color(0xFF8888AA),
            ),
          ),
        ],
      ],
    );
  }

  // ── Evolución ─────────────────────────────────────────────────────────────

  Widget _buildEvo() {
    if (_evoLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            const CircularProgressIndicator(
              color: Color(0xFFE63946),
              strokeWidth: 2,
            ),
            const SizedBox(height: 12),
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
    if (_evoError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text(
          _evoError!,
          textAlign: TextAlign.center,
          style: GoogleFonts.nunito(
            fontSize: 13,
            color: const Color(0xFF8888AA),
          ),
        ),
      );
    }
    if (_evoChain == null) return const SizedBox.shrink();

    final chain = _evoChain!;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 12,
      children: [
        for (int i = 0; i < chain.length; i++) ...[
          if (i > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Icon(
                Icons.arrow_forward,
                color: const Color(0xFF8888AA),
                size: 20,
              ),
            ),
          GestureDetector(
            onTap: () => widget.onSearchPokemon(chain[i].name),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                chain[i].image.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: chain[i].image,
                        width: 64,
                        height: 64,
                        fit: BoxFit.contain,
                      )
                    : const SizedBox(
                        width: 64,
                        height: 64,
                        child: Icon(Icons.catching_pokemon,
                            color: Colors.white24, size: 40),
                      ),
                const SizedBox(height: 6),
                Text(
                  chain[i].name,
                  style: GoogleFonts.nunito(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF8888AA),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

// ── Pokéball decorativa ────────────────────────────────────────────────────────

class _PokeballSvg extends StatelessWidget {
  final double size;
  const _PokeballSvg({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PokeballPainter(),
    );
  }
}

class _PokeballPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2 - 2;
    canvas.drawCircle(c, r, paint);
    canvas.drawLine(Offset(2, size.height / 2), Offset(size.width - 2, size.height / 2), paint);
    canvas.drawCircle(c, size.width * 0.14, paint);
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(c, size.width * 0.07, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
