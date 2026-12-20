import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// Web `view-statistika` — umumiy statistika, faollik grafigi,
/// kengaytirilgan tahlil va savol turlari.
class StatsTab extends StatefulWidget {
  const StatsTab({super.key, required this.onUpgrade});

  final VoidCallback onUpgrade;

  @override
  State<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends State<StatsTab> {
  List<TestItem> _tests = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final tests = await appState.fetchTests();
      if (mounted) {
        setState(() => _tests = tests);
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _error = e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  int get _totalQuestions =>
      _tests.fold(0, (sum, t) => sum + t.questionCount);

  double get _avgScore {
    final scored = _tests.where((t) => t.score > 0).toList();
    if (scored.isEmpty) {
      return 0;
    }
    return scored.fold(0, (sum, t) => sum + t.score) / scored.length;
  }

  int get _thisMonth {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1).millisecondsSinceEpoch;
    return _tests.where((t) => (t.createdAt ?? 0) >= start).length;
  }

  Map<String, ({int sum, int n})> get _bySubject {
    final map = <String, ({int sum, int n})>{};
    for (final t in _tests.where((t) => t.score > 0)) {
      final prev = map[t.subject] ?? (sum: 0, n: 0);
      map[t.subject] = (sum: prev.sum + t.score, n: prev.n + 1);
    }
    return map;
  }

  Map<String, int> get _typeCounts {
    final counts = {'mc': 0, 'tf': 0, 'short': 0, 'match': 0};
    for (final t in _tests) {
      final q = t.questionCount;
      final types = t.questionTypes;
      if (types.isEmpty) {
        continue;
      }
      if (types['mc'] == true) counts['mc'] = counts['mc']! + q;
      if (types['tf'] == true) counts['tf'] = counts['tf']! + (q * 0.15).round();
      if (types['short'] == true) {
        counts['short'] = counts['short']! + (q * 0.1).round();
      }
      if (types['match'] == true) {
        counts['match'] = counts['match']! + (q * 0.05).round();
      }
    }
    return counts;
  }

  @override
  Widget build(BuildContext context) {
    final premium = appState.user?.isPremium == true;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!, style: const TextStyle(color: AtgColors.red)),
            TextButton(onPressed: _load, child: Text(tr('Qayta urinish'))),
          ],
        ),
      );
    }

    final summary = AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHead(title: tr('Statistika'), icon: Icons.bar_chart),
          const SizedBox(height: 14),
          _StatRow(
            color: AtgColors.blue,
            label: tr('Yaratilgan testlar'),
            value: '${_tests.length}',
          ),
          _StatRow(
            color: AtgColors.green,
            label: tr('Yaratilgan savollar'),
            value: '$_totalQuestions',
          ),
          _StatRow(
            color: AtgColors.green,
            label: tr('O\'rtacha ball'),
            value: '${_avgScore.round()}%',
          ),
          _StatRow(
            color: AtgColors.orange,
            label: tr('Test mashqlari'),
            value: '$_thisMonth',
          ),
        ],
      ),
    );

    final activity = AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHead(title: tr('Faollik grafigi'), icon: Icons.show_chart),
          const SizedBox(height: 14),
          _ActivityChart(tests: _tests),
        ],
      ),
    );

    final advanced = AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHead(
              title: tr('Kengaytirilgan tahlil'),
              icon: Icons.diamond_outlined),
          const SizedBox(height: 14),
          if (premium)
            ..._advancedRows()
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  const Icon(Icons.lock_outline,
                      size: 22, color: AtgColors.sub),
                  const SizedBox(height: 8),
                  Text(
                    tr('Kengaytirilgan statistika — Pro imkoniyati'),
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr('Fanlar taqqoslash va chuqur tahlil Pro/Ultra rejalarida ochiladi.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 11.5, color: AtgColors.sub),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: widget.onUpgrade,
                    icon: const Icon(Icons.workspace_premium_outlined, size: 15),
                    label: Text(tr('Premium ga o\'tish'),
                        style: const TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

    final typesCard = AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHead(
              title: tr('Savol turlari bo\'yicha'),
              icon: Icons.pie_chart_outline),
          const SizedBox(height: 14),
          ..._typeBars(),
        ],
      ),
    );

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 760) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 10, child: summary),
                    const SizedBox(width: 16),
                    Expanded(flex: 13, child: activity),
                  ],
                );
              }
              return Column(
                children: [
                  summary,
                  const SizedBox(height: 16),
                  activity,
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 760) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: advanced),
                    const SizedBox(width: 16),
                    Expanded(child: typesCard),
                  ],
                );
              }
              return Column(
                children: [
                  advanced,
                  const SizedBox(height: 16),
                  typesCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _advancedRows() {
    final subjects = _bySubject;
    String best = '—';
    String worst = '—';
    var bestV = -1;
    var worstV = 101;
    subjects.forEach((sub, d) {
      if (d.n == 0) {
        return;
      }
      final avg = (d.sum / d.n).round();
      if (avg > bestV) {
        bestV = avg;
        best = '$sub ($avg%)';
      }
      if (avg < worstV) {
        worstV = avg;
        worst = '$sub ($avg%)';
      }
    });
    final answered =
        _tests.fold(0, (sum, t) => sum + t.answeredQuestions);
    final correct = _tests.fold(0, (sum, t) => sum + t.correctAnswers);
    final maxScore = _tests.fold(0, (max, t) => t.score > max ? t.score : max);

    return [
      _StatRow(
          color: AtgColors.primary,
          label: tr('Eng kuchli fan'),
          value: best),
      _StatRow(
          color: AtgColors.red, label: tr('Eng zaif fan'), value: worst),
      _StatRow(
          color: AtgColors.blue,
          label: tr('Ishlangan savollar'),
          value: '$answered'),
      _StatRow(
          color: AtgColors.purple,
          label: tr('To\'g\'ri javoblar'),
          value: '$correct'),
      _StatRow(
          color: AtgColors.orange,
          label: tr('Eng yuqori ball'),
          value: '$maxScore%'),
    ];
  }

  List<Widget> _typeBars() {
    final counts = _typeCounts;
    final total = counts.values.fold(0, (a, b) => a + b);
    final rows = [
      (label: tr('Test (variantli)'), key: 'mc', color: AtgColors.primary),
      (label: tr('To\'g\'ri / Noto\'g\'ri'), key: 'tf', color: AtgColors.blue),
      (label: tr('Qisqa javob'), key: 'short', color: AtgColors.purple),
      (label: tr('Moslashtirish'), key: 'match', color: AtgColors.green),
    ];

    if (total == 0) {
      return [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
            child: Text(tr('Hali ma\'lumot yo\'q'),
                style: const TextStyle(
                    fontSize: 12.5, color: AtgColors.sub)),
          ),
        ),
      ];
    }

    return [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 105,
                child: Text(
                  r.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AtgColors.sub),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const ColoredBox(color: Color(0xFFF0F1F7)),
                        FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor:
                              (counts[r.key]! / total).clamp(0.0, 1.0),
                          child: ColoredBox(color: r.color),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 38,
                child: Text(
                  '${((counts[r.key]! / total) * 100).round()}%',
                  textAlign: TextAlign.right,
                  style: const TextStyle(
                      fontSize: 11.5, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
    ];
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: AtgColors.soft(color, dark),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 12.5, color: AtgColors.sub)),
          ),
          Text(value,
              style: const TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _ActivityChart extends StatelessWidget {
  const _ActivityChart({required this.tests});

  final List<TestItem> tests;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final counts = <({String label, int count})>[];
    var maxCount = 1;
    for (var i = 29; i >= 0; i--) {
      final d = DateTime(now.year, now.month, now.day - i);
      final dayStart = d.millisecondsSinceEpoch;
      final dayEnd = DateTime(d.year, d.month, d.day + 1)
          .millisecondsSinceEpoch;
      final count = tests
          .where((t) =>
              (t.createdAt ?? 0) >= dayStart && (t.createdAt ?? 0) < dayEnd)
          .length;
      if (count > maxCount) {
        maxCount = count;
      }
      counts.add((label: '${d.month}/${d.day}', count: count));
    }

    return Column(
      children: [
        SizedBox(
          height: 130,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final c in counts)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: FractionallySizedBox(
                      alignment: Alignment.bottomCenter,
                      heightFactor: c.count == 0
                          ? 0.03
                          : ((c.count / maxCount) * 0.92 + 0.08),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [AtgColors.primary, AtgColors.purple],
                          ),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4)),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(counts.first.label,
                style: const TextStyle(fontSize: 10, color: AtgColors.sub)),
            Text(counts[15].label,
                style: const TextStyle(fontSize: 10, color: AtgColors.sub)),
            Text(counts.last.label,
                style: const TextStyle(fontSize: 10, color: AtgColors.sub)),
          ],
        ),
      ],
    );
  }
}
