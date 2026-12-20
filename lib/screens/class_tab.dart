import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'chat_screen.dart';
import 'test_take_screen.dart';

class ClassTab extends StatefulWidget {
  const ClassTab({super.key});

  @override
  State<ClassTab> createState() => _ClassTabState();
}

class _ClassTabState extends State<ClassTab> {
  SchoolClass? _class;
  List<Assignment> _assignments = [];
  List<Map<String, dynamic>> _rating = [];
  bool _loading = true;
  String? _error;
  String? _noClassMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
      _noClassMessage = null;
    });
    try {
      final cls = await appState.myClass();
      if (cls == null) {
        if (mounted) {
          setState(() =>
              _noClassMessage = tr('Siz hali sinfga qo\'shilmagansiz.'));
        }
        return;
      }
      final assignments = await appState.assignments();
      List<Map<String, dynamic>> rating = [];
      try {
        final data = await appState.classRating();
        final list = (data['students'] ?? data['rating'] ?? data['leaders']) as List?;
        rating = (list ?? const [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      } on ApiException catch (_) {
        // Reyting bo'lmasa ham sinf ko'rsatiladi.
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _class = cls;
        _assignments = assignments;
        _rating = rating;
      });
    } on ApiException catch (e) {
      if (mounted) {
        final msg = e.message.toLowerCase();
        setState(() {
          if (msg.contains('sinf')) {
            _noClassMessage = e.message;
          } else {
            _error = e.message;
          }
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openAssignment(Assignment assignment) async {
    if (assignment.done && assignment.runTestId != null) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TestTakeScreen(testId: assignment.runTestId!),
        ),
      );
      _load();
      return;
    }
    try {
      final testId = await appState.openAssignment(assignment.id);
      if (!mounted || testId == 0) {
        return;
      }
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TestTakeScreen(testId: testId)),
      );
      _load();
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
        children: [
          if (_error != null)
            AppCard(
              child: Column(
                children: [
                  Text(_error!, style: const TextStyle(color: AtgColors.red)),
                  const SizedBox(height: 8),
                  TextButton(
                      onPressed: _load, child: Text(tr('Qayta urinish'))),
                ],
              ),
            )
          else if (_noClassMessage != null)
            EmptyView(
              icon: Icons.groups_outlined,
              title: tr('Sinf topilmadi'),
              text: '${_noClassMessage!}\nO\'qituvchingiz sizni sinfga qo\'shishi kerak.',
              action: TextButton(
                  onPressed: _load, child: Text(tr('Yangilash'))),
            )
          else if (_class != null) ...[
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AtgColors.primary.withValues(alpha: 0.12),
                        child: const Icon(Icons.groups, color: AtgColors.primary),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_class!.name,
                                style: const TextStyle(
                                    fontSize: 17, fontWeight: FontWeight.w800)),
                            Text(
                              '${_class!.members} o\'quvchi'
                              '${_class!.teacherName != null ? ' • ${_class!.teacherName}' : ''}',
                              style: const TextStyle(
                                  fontSize: 12, color: AtgColors.sub),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(classId: _class!.id),
                          ),
                        ),
                        tooltip: tr('Sinf chati'),
                        icon: const Icon(Icons.forum_outlined,
                            color: AtgColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SectionTitle(tr('Topshiriqlar')),
            if (_assignments.isEmpty)
              AppCard(
                child: Text(tr('Hozircha topshiriq yo\'q.'),
                    style: const TextStyle(
                        fontSize: 13, color: AtgColors.sub)),
              )
            else
              ..._assignments.map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    onTap: () => _openAssignment(a),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      children: [
                        Icon(
                          a.done
                              ? Icons.task_alt
                              : Icons.play_circle_outline,
                          color: a.done ? AtgColors.green : AtgColors.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text(
                                '${a.subject ?? 'Topshiriq'} • ${a.questionCount} savol'
                                '${a.done && a.score != null ? ' • ${a.score}%' : ''}',
                                style: const TextStyle(
                                    fontSize: 12, color: AtgColors.sub),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          a.done ? Icons.chevron_right : Icons.arrow_forward,
                          color: AtgColors.sub,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            SectionTitle(tr('Sinf reytingi')),
            if (_rating.isEmpty)
              AppCard(
                child: Text(tr('Reyting hali shakllanmagan.'),
                    style: const TextStyle(
                        fontSize: 13, color: AtgColors.sub)),
              )
            else
              AppCard(
                child: Column(
                  children: List.generate(_rating.length, (i) {
                    final row = _rating[i];
                    final name = '${row['name'] ?? row['sender'] ?? 'O\'quvchi'}';
                    final score =
                        (row['avgScore'] ?? row['score'] ?? 0) as num;
                    final rank = (row['rank'] as num?)?.toInt() ?? i + 1;
                    return Padding(
                      padding: EdgeInsets.only(bottom: i == _rating.length - 1 ? 0 : 10),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 26,
                            child: Text('$rank',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700, fontSize: 13)),
                          ),
                          Expanded(
                            child: Text(name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13.5)),
                          ),
                          ScorePill(score: score.round()),
                        ],
                      ),
                    );
                  }),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
