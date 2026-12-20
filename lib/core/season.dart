import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'i18n.dart';
import 'theme.dart';

/// Mavsum temalari: qish, bahor, yoz, kuz.
enum AppSeason { qish, bahor, yoz, kuz }

/// Har bir mavsum uchun ranglar, belgilar va nom.
class SeasonStyle {
  const SeasonStyle({
    required this.uz,
    required this.ru,
    required this.en,
    required this.icon,
    required this.symbols,
    required this.symbolColor,
    required this.lightSpots,
    required this.darkSpots,
    required this.lightTop,
    required this.darkTop,
  });

  final String uz;
  final String ru;
  final String en;
  final IconData icon;

  /// Yomg'ir kabi tushadigan belgilar.
  final List<String> symbols;
  final Color symbolColor;

  /// Fon nur dog'lari (web `winter.css` gradientlari).
  final List<({Color color, Alignment at, double size})> lightSpots;
  final List<({Color color, Alignment at, double size})> darkSpots;

  /// Yuqoridagi yorug'lik rangi.
  final Color lightTop;
  final Color darkTop;
}

/// Web qishki effekt bilan bir xil: sovuq fon + qor uchqunlari.
const _qish = SeasonStyle(
  uz: 'Qish',
  ru: 'Зима',
  en: 'Winter',
  icon: Icons.ac_unit,
  symbols: ['❄', '❅', '❆'],
  symbolColor: Color(0xFF7DB8FF),
  lightTop: Color(0xFFEAF4FF),
  darkTop: Color(0xFF0F1826),
  lightSpots: [
    (color: Color(0x7360A5FA), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x4D7DD3FC), at: Alignment(1.1, 1.1), size: 0.75),
    (color: Color(0x59BFDBFE), at: Alignment(-1.1, 0.9), size: 0.65),
  ],
  darkSpots: [
    (color: Color(0x4D3884FF), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x2E0EA5E9), at: Alignment(1.1, 1.1), size: 0.75),
    (color: Color(0x293B82F6), at: Alignment(-1.1, 0.9), size: 0.65),
  ],
);

/// Bahor: pushti gullar va yashil barglar.
const _bahor = SeasonStyle(
  uz: 'Bahor',
  ru: 'Весна',
  en: 'Spring',
  icon: Icons.local_florist,
  symbols: ['🌸', '✿', '❀'],
  symbolColor: Color(0xFFF472B6),
  lightTop: Color(0xFFFFF4FA),
  darkTop: Color(0xFF1A1220),
  lightSpots: [
    (color: Color(0x59F472B6), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x474ADE80), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x33FBBF24), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
  darkSpots: [
    (color: Color(0x40BE185D), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x2E16A34A), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x24A16207), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
);

/// Yoz: issiq quyosh nuri va moviy osmon.
const _yoz = SeasonStyle(
  uz: 'Yoz',
  ru: 'Лето',
  en: 'Summer',
  icon: Icons.wb_sunny,
  symbols: ['✦', '✧', '☀'],
  symbolColor: Color(0xFFFBBF24),
  lightTop: Color(0xFFFFFBEB),
  darkTop: Color(0xFF16150E),
  lightSpots: [
    (color: Color(0x6BFBBF24), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x4D38BDF8), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x40FDE047), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
  darkSpots: [
    (color: Color(0x38B45309), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x2E0EA5E9), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x1FFACC15), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
);

/// Kuz: sarg'aygan barglar va issiq ohang.
const _kuz = SeasonStyle(
  uz: 'Kuz',
  ru: 'Осень',
  en: 'Autumn',
  icon: Icons.eco,
  symbols: ['🍂', '🍁', '❦'],
  symbolColor: Color(0xFFF97316),
  lightTop: Color(0xFFFFF7ED),
  darkTop: Color(0xFF1A130D),
  lightSpots: [
    (color: Color(0x61F97316), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x47EAB308), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x38B45309), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
  darkSpots: [
    (color: Color(0x4D9A3412), at: Alignment(0, -1.1), size: 0.95),
    (color: Color(0x33A16207), at: Alignment(1.1, 1.05), size: 0.75),
    (color: Color(0x2978350F), at: Alignment(-1.1, 0.9), size: 0.6),
  ],
);

extension AppSeasonStyle on AppSeason {
  SeasonStyle get style => switch (this) {
        AppSeason.qish => _qish,
        AppSeason.bahor => _bahor,
        AppSeason.yoz => _yoz,
        AppSeason.kuz => _kuz,
      };

  String localized(AppLang lang) => switch (lang) {
        AppLang.uz => style.uz,
        AppLang.ru => style.ru,
        AppLang.en => style.en,
      };

  static AppSeason fromName(String? name) => switch (name) {
        'bahor' => AppSeason.bahor,
        'yoz' => AppSeason.yoz,
        'kuz' => AppSeason.kuz,
        _ => AppSeason.qish,
      };
}

/// Mavsum foni: nur dog'lari bilan yumshoq gradient.
class SeasonBackground extends StatelessWidget {
  const SeasonBackground({
    super.key,
    required this.season,
    required this.dark,
  });

  final AppSeason season;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final style = season.style;
    final spots = dark ? style.darkSpots : style.lightSpots;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            dark ? style.darkTop : style.lightTop,
            dark ? AtgColors.darkBg : AtgColors.bg,
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final spot in spots)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: spot.at,
                  radius: spot.size,
                  colors: [spot.color, spot.color.withValues(alpha: 0)],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tushayotgan qor / gul / barg / quyosh uchqunlari.
/// Klikni to'smaydi (`IgnorePointer`).
class SeasonParticles extends StatefulWidget {
  const SeasonParticles({
    super.key,
    required this.season,
    required this.dark,
  });

  final AppSeason season;
  final bool dark;

  @override
  State<SeasonParticles> createState() => _SeasonParticlesState();
}

class _SeasonParticlesState extends State<SeasonParticles>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();

  final math.Random _random = math.Random(17);
  late List<_Particle> _particles = _build(widget.season);

  List<_Particle> _build(AppSeason season) {
    final symbols = season.style.symbols;
    return List.generate(26, (i) {
      return _Particle(
        x: _random.nextDouble(),
        start: _random.nextDouble(),
        speed: 0.55 + _random.nextDouble() * 0.65,
        drift: (_random.nextDouble() - 0.5) * 120,
        size: 10 + _random.nextDouble() * 14,
        symbol: symbols[i % symbols.length],
        opacity: 0.45 + _random.nextDouble() * 0.45,
      );
    });
  }

  @override
  void didUpdateWidget(covariant SeasonParticles oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.season != widget.season) {
      _particles = _build(widget.season);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.dark
        ? Colors.white
        : widget.season.style.symbolColor;
    return IgnorePointer(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  for (final p in _particles)
                    _buildParticle(p, w, h, color),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildParticle(_Particle p, double w, double h, Color color) {
    final t = (_controller.value * p.speed + p.start) % 1.0;
    final y = -0.12 * h + t * 1.32 * h;
    final wave = math.sin(t * math.pi * 2) * p.drift;
    final opacity = t < 0.1
        ? t / 0.1
        : t > 0.9
            ? (1 - t) / 0.1
            : 1.0;
    return Positioned(
      left: p.x * w + wave,
      top: y,
      child: Opacity(
        opacity: (opacity * p.opacity).clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: t * math.pi * 2,
          child: Text(
            p.symbol,
            style: TextStyle(
              fontSize: p.size,
              color: color,
              shadows: widget.dark
                  ? const [Shadow(color: Color(0x55000000), blurRadius: 6)]
                  : const [
                      Shadow(color: Color(0x55FFFFFF), blurRadius: 4),
                    ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.x,
    required this.start,
    required this.speed,
    required this.drift,
    required this.size,
    required this.symbol,
    required this.opacity,
  });

  final double x;
  final double start;
  final double speed;
  final double drift;
  final double size;
  final String symbol;
  final double opacity;
}
