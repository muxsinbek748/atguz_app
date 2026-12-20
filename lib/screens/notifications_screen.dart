import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<AppNotification> _items = [];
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
      final items = await appState.fetchNotifications();
      if (mounted) {
        setState(() => _items = items);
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

  Future<void> _markAllRead() async {
    try {
      await appState.markNotificationsRead();
      _load();
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _items.where((n) => !n.read).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('Bildirishnomalar')),
        actions: [
          if (unread > 0)
            TextButton(onPressed: _markAllRead, child: Text(tr('O\'qildi'))),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? ListView(
                    padding: const EdgeInsets.all(24),
                    children: [
                      Text(_error!, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      TextButton(
                          onPressed: _load, child: Text(tr('Qayta urinish'))),
                    ],
                  )
                : _items.isEmpty
                    ? ListView(
                        children: [
                          EmptyView(
                            icon: Icons.notifications_none,
                            title: tr('Bildirishnoma yo\'q'),
                            text: tr('Yangi xabarlar shu yerda chiqadi.'),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final n = _items[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    n.read
                                        ? Icons.notifications_none
                                        : Icons.notifications_active,
                                    color: n.read
                                        ? AtgColors.sub
                                        : AtgColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          n.title,
                                          style: TextStyle(
                                            fontWeight: n.read
                                                ? FontWeight.w500
                                                : FontWeight.w700,
                                            fontSize: 14,
                                          ),
                                        ),
                                        if (n.message.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(n.message,
                                              style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color: AtgColors.sub)),
                                        ],
                                        const SizedBox(height: 4),
                                        Text(formatTime(n.time),
                                            style: const TextStyle(
                                                fontSize: 11,
                                                color: AtgColors.sub)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
