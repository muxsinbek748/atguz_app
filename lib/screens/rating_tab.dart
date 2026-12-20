import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';

/// Web `view-reyting` — o'z o'rni, TOP 3 podium va umumiy ro'yxat.
class RatingTab extends StatefulWidget {
  const RatingTab({super.key});

  @override
  State<RatingTab> createState() => _RatingTabState();
}

class _RatingTabState extends State<RatingTab> {
  List<LeaderEntry> _leaders = [];
  LeaderEntry? _me;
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
      final data = await appState.leaderboard();
      if (!mounted) {
        return;
      }
      final leaders = ((data['leaders'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => LeaderEntry.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      LeaderEntry? me;
      for (final l in leaders) {
        if (l.isMe) {
          me = l;
          break;
        }
      }
      final myRank = data['myRank'];
      if (me == null && myRank is Map) {
        me = LeaderEntry.fromJson(Map<String, dynamic>.from(myRank));
      }
      setState(() {
        _leaders = leaders;
        _me = me;
      });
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

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHead(
                  title: tr('Umumiy reyting'),
                  icon: Icons.emoji_events_outlined,
                  trailing: TextButton(
                    onPressed: _load,
                    child: Text(tr('Yangilash'),
                        style: const TextStyle(fontSize: 13)),
                  ),
                ),
                Text(
                  tr('Barcha foydalanuvchilar o\'rtasidagi reyting — o\'rtacha ball asosida.'),
                  style: const TextStyle(fontSize: 12, color: AtgColors.sub),
                ),
                const SizedBox(height: 14),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null)
                  Column(
                    children: [
                      Text(_error!,
                          style: const TextStyle(color: AtgColors.red)),
                      TextButton(
                          onPressed: _load,
                          child: Text(tr('Qayta urinish'))),
                    ],
                  )
                else if (_leaders.isEmpty)
                  EmptyView(
                    icon: Icons.leaderboard_outlined,
                    title: tr('Reyting bo\'sh'),
                    text: tr('Test topshirgan foydalanuvchilar shu yerda ko\'rinadi.'),
                  )
                else ...[
                  if (_me != null) _MyCard(entry: _me!),
                  _Podium(leaders: _leaders),
                  const SizedBox(height: 6),
                  for (final entry in _leaders.skip(3))
                    _RatingRow(entry: entry),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MyCard extends StatelessWidget {
  const _MyCard({required this.entry});

  final LeaderEntry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: navGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Text('#${entry.rank}',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${entry.name} — ${tr('siz')}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700)),
                Text('${entry.testsTaken} ${tr('test')}',
                    style: const TextStyle(
                        color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          Text('${entry.avgScore}%',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({required this.leaders});

  final List<LeaderEntry> leaders;

  static const _medals = ['🥇', '🥈', '🥉'];
  static const _styles = [
    (order: 2, bg: Color(0xFFFFF9E6), border: Color(0xFFF3D47A)),
    (order: 1, bg: Color(0xFFF4F6FB), border: Color(0xFFC8CFDC)),
    (order: 3, bg: Color(0xFFFDF1E4), border: Color(0xFFEEBE8D)),
  ];

  @override
  Widget build(BuildContext context) {
    final top = leaders.take(3).toList();
    if (top.isEmpty) {
      return const SizedBox.shrink();
    }
    final cards = <Widget>[];
    for (var i = 0; i < top.length; i++) {
      final l = top[i];
      final st = _styles[i];
      cards.add(
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
            decoration: BoxDecoration(
              color: st.bg,
              border: Border.all(color: st.border),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(_medals[i], style: const TextStyle(fontSize: 26)),
                const SizedBox(height: 6),
                Text(
                  l.isMe ? '${l.name} • ${tr('siz')}' : l.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                ShaderMask(
                  shaderCallback: (rect) => brandGradient.createShader(rect),
                  child: Text('${l.avgScore}%',
                      style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ),
                Text('${l.testsTaken} ${tr('test')}',
                    style: const TextStyle(
                        fontSize: 10.5, color: AtgColors.sub)),
              ],
            ),
          ),
        ),
      );
    }
    return Row(children: cards);
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.entry});

  final LeaderEntry entry;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: entry.isMe
            ? AtgColors.soft(AtgColors.primary, dark)
            : Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: entry.isMe
              ? AtgColors.primary
              : (dark ? AtgColors.darkBorder : AtgColors.border),
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF2A2D3A) : AtgColors.bg,
              shape: BoxShape.circle,
              border: Border.all(
                  color: dark ? AtgColors.darkBorder : AtgColors.border),
            ),
            child: Text('${entry.rank}',
                style: const TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.isMe ? '${entry.name} • ${tr('siz')}' : entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700)),
                Text('${entry.testsTaken} ${tr('test')}',
                    style: const TextStyle(
                        fontSize: 11, color: AtgColors.sub)),
              ],
            ),
          ),
          Text('${entry.avgScore}%',
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AtgColors.green)),
        ],
      ),
    );
  }
}
