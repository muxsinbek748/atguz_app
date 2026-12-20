import 'package:material_ui/material_ui.dart';

import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import 'common.dart';

/// Web ilovadagi chap panel (sidebar) bilan bir xil ko'rinish.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.onPremium,
    required this.onLogout,
  });

  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onPremium;
  final Future<void> Function() onLogout;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_outlined, label: 'Dashboard'),
    (icon: Icons.edit_note, label: 'Test yaratish'),
    (icon: Icons.folder_open, label: 'Mening testlarim'),
    (icon: Icons.groups_outlined, label: 'Sinf'),
    (icon: Icons.show_chart, label: 'Natijalar'),
    (icon: Icons.pie_chart_outline, label: 'Statistika'),
    (icon: Icons.emoji_events_outlined, label: 'Reyting'),
    (icon: Icons.workspace_premium_outlined, label: 'Premium'),
    (icon: Icons.settings_outlined, label: 'Sozlamalar'),
  ];

  String? get _avatarUrl {
    final raw = appState.user?.avatarUrl;
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return raw.startsWith('http') ? raw : '${appState.serverUrl}/$raw';
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final user = appState.user;
    final premium = user?.isPremium == true;
    final maxCredits = premium ? 999 : AppState.maxCredits;
    final credits = user?.credits ?? 0;

    return Material(
      color: dark ? AtgColors.darkCard : Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Brand
            Center(
              child: Container(
                width: 96,
                height: 96,
                margin: const EdgeInsets.only(bottom: 8),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/icon/icon.png',
                  width: 96,
                  height: 96,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Text(
                    'ATG',
                    style: TextStyle(
                      color: AtgColors.primary,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            const Text(
              'AI TEST GENERATOR',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AtgColors.sub,
              ),
            ),
            const SizedBox(height: 18),

            // Nav
            for (var i = 0; i < _items.length; i++) _NavItem(
              icon: _items[i].icon,
              label: _items[i].label,
              active: i == selected,
              onTap: () => onSelect(i),
            ),
            const SizedBox(height: 18),

            // Kreditlar
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: dark ? AtgColors.darkCard : const Color(0xFFF7F8FC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: dark ? AtgColors.darkBorder : AtgColors.border,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monetization_on_outlined,
                          size: 15, color: AtgColors.orange),
                      const SizedBox(width: 6),
                      Text(tr('AI Kreditlar'),
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: premium ? tr('Cheksiz') : '$credits',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        if (!premium)
                          TextSpan(
                            text: ' / $maxCredits',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AtgColors.sub),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProgressBar(
                    value: premium ? 1 : credits / maxCredits,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    premium
                        ? tr('Cheksiz imkoniyatlar faol!')
                        : (credits <= 5
                            ? '${tr('Kam qoldi')}: $credits'
                            : '${tr('Bugun')}: $credits/$maxCredits'),
                    style: TextStyle(
                      fontSize: 11,
                      color: premium
                          ? AtgColors.green
                          : (credits <= 5 ? AtgColors.red : AtgColors.sub),
                      fontWeight:
                          credits <= 5 && !premium ? FontWeight.w600 : null,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onPremium,
                      icon: const Icon(Icons.shopping_cart_outlined, size: 14),
                      label: Text(tr('Kreditlar sotib olish'),
                          style: const TextStyle(fontSize: 12.5)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        foregroundColor:
                            dark ? AtgColors.darkText : AtgColors.text,
                        side: BorderSide(
                            color: dark
                                ? AtgColors.darkBorder
                                : const Color(0xFFDFE1EE)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Premium
            if (!premium)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AtgColors.primary, Color(0xFF4338CA)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium_outlined,
                            size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            tr('Premium imkoniyatlarga ega bo\'ling!'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    for (final f in const [
                      'Cheksiz test yaratish',
                      'PDF, DOCX import',
                      'Kengaytirilgan statistika',
                      'Reklamasiz foydalanish',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.star, size: 10, color: Colors.white70),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(tr(f),
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.white70)),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onPremium,
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AtgColors.primaryDeep,
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(tr('Premium ga o\'tish'),
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 12.5)),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: brandGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.workspace_premium,
                            size: 16, color: Colors.white),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            user?.planLabel ?? 'Premium',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(tr('Cheksiz imkoniyatlar faol!'),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white70)),
                  ],
                ),
              ),
            const SizedBox(height: 18),

            // Profil
            Row(
              children: [
                UserAvatar(
                  name: user?.name ?? '',
                  url: _avatarUrl,
                  size: 38,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.name ?? tr('Foydalanuvchi'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        user?.planLabel ?? tr('Bepul reja'),
                        style: const TextStyle(
                            fontSize: 11, color: AtgColors.sub),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () async {
                    final ok = await confirmDialog(
                      context,
                      title: 'Chiqish',
                      message: 'Hisobdan chiqmoqchimisiz?',
                      okText: 'Chiqish',
                    );
                    if (ok) {
                      await onLogout();
                    }
                  },
                  tooltip: 'Chiqish',
                  icon: const Icon(Icons.logout, size: 18, color: AtgColors.sub),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(12);
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Material(
        color: active
            ? Colors.transparent
            : Colors.transparent,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            gradient: active ? navGradient : null,
            borderRadius: radius,
            boxShadow: active
                ? [
                    BoxShadow(
                      color: AtgColors.primary.withValues(alpha: 0.45),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            hoverColor: dark ? const Color(0xFF22253A) : const Color(0xFFF4F5FA),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                children: [
                  SizedBox(
                    width: 18,
                    child: Icon(
                      icon,
                      size: 17,
                      color: active
                          ? Colors.white
                          : (dark ? const Color(0xFFC7CAD9) : const Color(0xFF4A4F63)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child:                       Text(
                        tr(label),
                        style: TextStyle(
                          fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: active
                            ? Colors.white
                            : (dark ? const Color(0xFFC7CAD9) : const Color(0xFF4A4F63)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

