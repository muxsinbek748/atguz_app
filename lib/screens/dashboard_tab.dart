import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/export_service.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import '../widgets/test_tile.dart';
import 'test_take_screen.dart';

/// Web `view-dashboard` — salomlashish, 4 stat karta, tezkor harakatlar
/// va so'nggi testlar.
class DashboardTab extends StatefulWidget {
  const DashboardTab({
    super.key,
    required this.onOpenNotifications,
    required this.onOpenProfile,
    required this.onGoto,
  });

  final Future<void> Function() onOpenNotifications;
  final VoidCallback onOpenProfile;
  final ValueChanged<int> onGoto;

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  List<TestItem> _tests = [];
  int _unread = 0;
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
      final results = await Future.wait([
        appState.fetchTests(),
        appState.refreshProfile(),
      ]);
      final notifications = await appState.fetchNotifications();
      if (!mounted) {
        return;
      }
      setState(() {
        _tests = results[0] as List<TestItem>;
        _unread = notifications.where((n) => !n.read).length;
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

  String? get _avatarUrl {
    final raw = appState.user?.avatarUrl;
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return raw.startsWith('http') ? raw : '${appState.serverUrl}/$raw';
  }

  int get _totalQuestions => _tests.fold(0, (sum, t) => sum + t.questionCount);

  double get _avgScore {
    final done = _tests.where((t) => t.score > 0).toList();
    if (done.isEmpty) {
      return 0;
    }
    return done.fold(0, (sum, t) => sum + t.score) / done.length;
  }

  Future<void> _export(TestItem test, String format) async {
    try {
      final path = await exportTestFile(test, format);
      if (mounted) {
        showSnack(context, 'Saqlandi: $path');
      }
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    }
  }

  Future<void> _openTest(TestItem test) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TestTakeScreen(testId: test.id)),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.user;
    final premium = user?.isPremium == true;
    final credits = user?.credits ?? 0;
    final maxCredits = premium ? 999 : AppState.maxCredits;
    final firstName = (user?.name ?? '').split(' ').first;

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Topbar
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    firstName.isEmpty
                        ? '${tr('Xush kelibsiz')}! 👋'
                        : '${tr('Xush kelibsiz')}, $firstName! 👋',
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  onPressed: widget.onOpenNotifications,
                  tooltip: 'Bildirishnomalar',
                  icon: Badge(
                    isLabelVisible: _unread > 0,
                    label: Text('$_unread'),
                    child: const Icon(Icons.notifications_none, size: 22),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: widget.onOpenProfile,
                  child: UserAvatar(
                    name: user?.name ?? '',
                    url: _avatarUrl,
                    size: 42,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stat kartalar
          _StatGrid(children: [
            _StatCard(
              icon: Icons.edit_note,
              color: AtgColors.blue,
              label: tr('Jami testlar'),
              value: '${_tests.length}',
              delta: tr('bu oyda'),
            ),
            _StatCard(
              icon: Icons.school_outlined,
              color: AtgColors.green,
              label: tr('Yaratilgan savollar'),
              value: '$_totalQuestions',
              delta: tr('bu oyda'),
            ),
            _StatCard(
              icon: Icons.my_location,
              color: AtgColors.orange,
              label: tr('O\'rtacha ball'),
              value: '${_avgScore.round()}%',
              delta: tr('bu oyda'),
            ),
            _StatCard(
              icon: Icons.diamond_outlined,
              color: AtgColors.purple,
              label: tr('AI Kreditlar'),
              value: premium ? tr('Cheksiz') : '$credits / $maxCredits',
              progress: premium ? 1 : credits / maxCredits,
            ),
          ]),
          const SizedBox(height: 20),

          SectionTitle(tr('Tezkor harakatlar')),
          _ActionGrid(children: [
            _ActionCard(
              title: tr('Yangi test yaratish'),
              text: tr('AI yordamida yangi test yaratishni boshlang'),
              color: AtgColors.primary,
              icon: Icons.add,
              onTap: () => widget.onGoto(1),
            ),
            _ActionCard(
              title: tr('Fayldan test yaratish'),
              text: tr('PDF, DOCX yoki TXT fayl yuklang'),
              color: AtgColors.green,
              icon: Icons.add,
              onTap: () => widget.onGoto(1),
            ),
            _ActionCard(
              title: tr('Mavzudan test yaratish'),
              text: tr('Mavzu kiriting, AI test yaratadi'),
              color: AtgColors.purple,
              icon: Icons.menu_book_outlined,
              onTap: () => widget.onGoto(1),
            ),
          ]),
          const SizedBox(height: 20),

          // So'nggi testlar
          AppCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                  child: SectionHead(
                    title: tr('So\'nggi testlar'),
                    trailing: TextButton(
                      onPressed: () => widget.onGoto(2),
                      child: Text(tr('Barchasini ko\'rish'),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: CircularProgressIndicator(),
                  )
                else if (_error != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(_error!,
                            style: const TextStyle(color: AtgColors.red)),
                        TextButton(
                            onPressed: _load, child: Text(tr('Qayta urinish'))),
                      ],
                    ),
                  )
                else if (_tests.isEmpty)
                  EmptyView(
                    icon: Icons.folder_open,
                    title: tr('Hali testlar yo\'q'),
                    text: tr('Birinchi testingizni AI yordamida yarating.'),
                  )
                else
                  ..._tests.take(5).map(
                        (test) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TestTile(
                            test: test,
                            onTap: () => _openTest(test),
                            onExport: (format) => _export(test, format),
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

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 4 : 2;
        final spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    this.delta,
    this.progress,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String? delta;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AtgColors.soft(color, dark),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: color),
          ),
          const SizedBox(height: 12),
          Text(label,
              style: const TextStyle(fontSize: 13, color: AtgColors.sub)),
          const SizedBox(height: 4),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          if (progress != null)
            ProgressBar(value: progress!)
          else if (delta != null)
            Row(
              children: [
                const Icon(Icons.trending_up,
                    size: 12, color: AtgColors.green),
                const SizedBox(width: 4),
                Text(delta!,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AtgColors.green,
                        fontWeight: FontWeight.w600)),
              ],
            ),
        ],
      ),
    );
  }
}

class _ActionGrid extends StatelessWidget {
  const _ActionGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 760 ? 3 : 1;
        final spacing = 12.0;
        final width =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.text,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String text;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: AtgColors.soft(color, dark),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 14.5, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(text,
                  style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.color
                          ?.withValues(alpha: 0.7))),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
