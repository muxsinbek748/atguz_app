import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// Web `view-natijalar` — fanlar bo'yicha natijalar jadvali.
class ResultsTab extends StatefulWidget {
  const ResultsTab({super.key});

  @override
  State<ResultsTab> createState() => _ResultsTabState();
}

class _ResultsTabState extends State<ResultsTab> {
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

  Map<String, ({int count, int totalScore})> get _bySubject {
    final map = <String, ({int count, int totalScore})>{};
    for (final t in _tests) {
      final prev = map[t.subject] ?? (count: 0, totalScore: 0);
      map[t.subject] = (
        count: prev.count + 1,
        totalScore: prev.totalScore + t.score,
      );
    }
    return map;
  }

  @override
  Widget build(BuildContext context) {
    final subjects = _bySubject;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionHead(
                  title: tr('Fanlar bo\'yicha natijalar'),
                  icon: Icons.show_chart,
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Column(
                    children: [
                      Text(_error!,
                          style: const TextStyle(color: AtgColors.red)),
                      const SizedBox(height: 8),
                      TextButton(
                          onPressed: _load,
                          child: Text(tr('Qayta urinish'))),
                    ],
                  )
                else if (subjects.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(tr('Hali natijalar yo\'q'),
                          style: const TextStyle(
                              color: AtgColors.sub, fontSize: 13)),
                    ),
                  )
                else ...[
                  const _HeaderRow(),
                  for (final entry in subjects.entries) ...[
                    const Divider(height: 1),
                    _SubjectRow(
                      subject: entry.key,
                      count: entry.value.count,
                      avg: entry.value.count > 0
                          ? (entry.value.totalScore / entry.value.count).round()
                          : 0,
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(tr('Fan'),
                style: const TextStyle(
                    fontSize: 11.5, color: AtgColors.sub)),
          ),
          Expanded(
            flex: 2,
            child: Text(tr('Testlar soni'),
                style: const TextStyle(
                    fontSize: 11.5, color: AtgColors.sub)),
          ),
          Expanded(
            flex: 3,
            child: Text(tr('O\'rtacha ball'),
                textAlign: TextAlign.right,
                style: const TextStyle(
                    fontSize: 11.5, color: AtgColors.sub)),
          ),
        ],
      ),
    );
  }
}

class _SubjectRow extends StatelessWidget {
  const _SubjectRow({
    required this.subject,
    required this.count,
    required this.avg,
  });

  final String subject;
  final int count;
  final int avg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              subject,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text('$count', style: const TextStyle(fontSize: 13)),
          ),
          Expanded(
            flex: 3,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  '$avg%',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AtgColors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 70,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF0F5),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (avg / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AtgColors.green,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
