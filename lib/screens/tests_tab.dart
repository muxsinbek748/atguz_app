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

class TestsTab extends StatefulWidget {
  const TestsTab({super.key});

  @override
  State<TestsTab> createState() => _TestsTabState();
}

class _TestsTabState extends State<TestsTab> {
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

  List<TestItem> get _filtered => _tests;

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

  Future<void> _open(TestItem test) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TestTakeScreen(testId: test.id)),
    );
    _load();
  }

  Future<void> _delete(TestItem test) async {
    final ok = await confirmDialog(
      context,
      title: tr('Testni o\'chirish'),
      message: '"${test.name}" ${tr('o\'chirilsinmi?')}',
      okText: tr('O\'chirish'),
    );
    if (!ok) {
      return;
    }
    try {
      await appState.deleteTest(test.id);
      if (mounted) {
        showSnack(context, tr('Test o\'chirildi'));
      }
      _load();
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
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
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                  child: SectionHead(
                    title: tr('Mening testlarim'),
                    icon: Icons.folder_open,
                  ),
                ),
                if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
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
          else if (_filtered.isEmpty)
            EmptyView(
              icon: Icons.folder_open,
              title: tr('Hali testlar yo\'q'),
              text: tr('Yangi test yaratishni boshlang!'),
            )
          else
            ..._filtered.map(
              (test) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TestTile(
                  test: test,
                  onTap: () => _open(test),
                  onDelete: () => _delete(test),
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
