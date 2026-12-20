import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/i18n.dart';
import '../widgets/app_sidebar.dart';
import 'class_tab.dart';
import 'create_test_screen.dart';
import 'dashboard_tab.dart';
import 'notifications_screen.dart';
import 'premium_tab.dart';
import 'profile_tab.dart';
import 'rating_tab.dart';
import 'results_tab.dart';
import 'stats_tab.dart';
import 'tests_tab.dart';

/// Web ilovadagi kabi: chap panel + asosiy kolonka.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  static const _titles = [
    'Dashboard',
    'Test yaratish',
    'Mening testlarim',
    'Sinf',
    'Natijalar',
    'Statistika',
    'Reyting',
    'Premium',
    'Sozlamalar',
  ];

  void _select(int index) {
    setState(() => _index = index);
    if (_scaffoldKey.currentState?.isDrawerOpen == true) {
      Navigator.pop(context);
    }
  }

  Widget _view(int index) {
    return switch (index) {
      0 => DashboardTab(
          onOpenNotifications: _openNotifications,
          onOpenProfile: () => _select(8),
          onGoto: _select,
        ),
      1 => CreateTestScreen(embedded: true, onCreated: () => _select(2)),
      2 => const TestsTab(),
      3 => const ClassTab(),
      4 => const ResultsTab(),
      5 => StatsTab(onUpgrade: () => _select(7)),
      6 => const RatingTab(),
      7 => PremiumTab(onSelectTab: _select),
      _ => const ProfileTab(),
    };
  }

  Future<void> _openNotifications() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NotificationsScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sidebar = AppSidebar(
      selected: _index,
      onSelect: _select,
      onPremium: () => _select(7),
      onLogout: appState.logout,
    );
    final pages = IndexedStack(
      index: _index,
      children: [for (var i = 0; i < 9; i++) _view(i)],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 900) {
          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 232, child: sidebar),
                      const SizedBox(width: 22),
                      Expanded(child: pages),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          key: _scaffoldKey,
          drawer: Drawer(child: SafeArea(child: sidebar)),
          appBar: AppBar(
            title: Text(
              tr(_titles[_index]),
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            leading: IconButton(
              icon: const Icon(Icons.menu),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
          ),
          body: pages,
        );
      },
    );
  }
}
