import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Web `view-premium` — rejalar va rol/reja almashtirish.
class PremiumTab extends StatefulWidget {
  const PremiumTab({super.key, required this.onSelectTab});

  final ValueChanged<int> onSelectTab;

  @override
  State<PremiumTab> createState() => _PremiumTabState();
}

class _PremiumTabState extends State<PremiumTab> {
  String? _busyPlan;

  Future<void> _switch(String plan, String label) async {
    final ok = await confirmDialog(
      context,
      title: 'Rejani almashtirish',
      message: '$label rejasiga o\'tasizmi? Bu bepul va istalgan vaqtda qaytarish mumkin.',
      okText: 'Ha, o\'tish',
    );
    if (!ok || _busyPlan != null) {
      return;
    }
    setState(() => _busyPlan = plan);
    try {
      await appState.switchPlan(plan);
      if (mounted) {
        showSnack(context, 'Reja o\'zgartirildi: $label');
      }
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _busyPlan = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.user;
    final plan = user?.plan ?? 'free';
    final isTeacher = plan.startsWith('teacher');
    final isStudent = plan.startsWith('student');

    final freeCard = _PlanCard(
      icon: Icons.eco_outlined,
      color: AtgColors.green,
      title: tr('Bepul'),
      price: '0',
      features: [
        (tr('Kuniga 30 ta kredit (har kuni yangilanadi)'), true),
        (tr('Kuniga 3 ta test yaratish'), true),
        (tr('Asosiy statistika'), true),
        (tr('PDF/DOCX eksport'), false),
        (tr('Rasmli testlar yaratish'), false),
        (tr('Reklamasiz'), false),
      ],
      buttonLabel:
          plan == 'free' ? tr('Hozirgi reja') : tr('Bepulga o\'tish'),
      onPressed: plan == 'free' ? null : () => _switch('free', 'Bepul'),
      busy: _busyPlan == 'free',
    );

    final proCard = _PlanCard(
      icon: Icons.rocket_launch_outlined,
      color: AtgColors.primary,
      title: 'Pro',
      price: '29,000',
      featured: true,
      features: [
        (tr('Cheksiz test yaratish'), true),
        (tr('Cheksiz savollar'), true),
        (tr('Kengaytirilgan statistika'), true),
        (tr('PDF/DOCX eksport'), true),
        (tr('Rasmli testlar (kuniga 1 ta)'), true),
        (tr('Reklamasiz'), true),
      ],
      buttonLabel: plan == 'pro' ? tr('Hozirgi reja') : tr('Sotib olish'),
      onPressed: plan == 'pro'
          ? null
          : () => showSnack(context, 'To\'lov tizimi hali ulanmagan'),
    );

    final ultraCard = _PlanCard(
      icon: Icons.diamond_outlined,
      color: AtgColors.orange,
      title: 'Ultra',
      price: '49,000',
      features: [
        (tr('Cheksiz test yaratish'), true),
        (tr('Cheksiz savollar'), true),
        (tr('Kengaytirilgan statistika'), true),
        (tr('PDF/DOCX eksport'), true),
        (tr('Rasmli testlar (cheksiz)'), true),
        (tr('Reklamasiz'), true),
      ],
      buttonLabel: plan == 'ultra' ? tr('Hozirgi reja') : tr('Sotib olish'),
      onPressed: plan == 'ultra'
          ? null
          : () => showSnack(context, 'To\'lov tizimi hali ulanmagan'),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 26),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AtgColors.primary, Color(0xFF4338CA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              const Icon(Icons.workspace_premium,
                  color: Colors.white, size: 38),
              const SizedBox(height: 12),
              Text(tr('Premium ga o\'ting'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(tr('Barcha imkoniyatlarni cheksiz foydalaning'),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 13.5)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 860;
            final cards = [freeCard, proCard, ultraCard];
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < cards.length; i++) ...[
                    if (i > 0) const SizedBox(width: 16),
                    Expanded(child: cards[i]),
                  ],
                ],
              );
            }
            return Column(
              children: [
                for (final c in cards) ...[
                  c,
                  const SizedBox(height: 14),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHead(
                  title: tr('Rol / rejani almashtirish'),
                  icon: Icons.swap_horiz),
              const SizedBox(height: 4),
              Text(
                tr('O\'qituvchi, o\'quvchi yoki bepul rejaga o\'tish — bepul va istalgan vaqtda.'),
                style: const TextStyle(fontSize: 13, color: AtgColors.sub),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _RoleButton(
                    label: tr('O\'qituvchi bo\'lish'),
                    icon: Icons.co_present_outlined,
                    active: isTeacher,
                    busy: _busyPlan == 'teacher',
                    onPressed: isTeacher
                        ? null
                        : () => _switch('teacher', 'O\'qituvchi'),
                  ),
                  _RoleButton(
                    label: tr('O\'quvchi bo\'lish'),
                    icon: Icons.school_outlined,
                    active: isStudent,
                    busy: _busyPlan == 'student',
                    onPressed: isStudent
                        ? null
                        : () => _switch('student', 'O\'quvchi'),
                  ),
                  _RoleButton(
                    label: tr('Bepulga o\'tish'),
                    icon: Icons.eco_outlined,
                    active: plan == 'free',
                    busy: _busyPlan == 'free',
                    onPressed:
                        plan == 'free' ? null : () => _switch('free', 'Bepul'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.price,
    required this.features,
    required this.buttonLabel,
    required this.onPressed,
    this.featured = false,
    this.busy = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String price;
  final List<(String, bool)> features;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final bool featured;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: featured
              ? AtgColors.primary
              : (Theme.of(context).brightness == Brightness.dark
                  ? AtgColors.darkBorder
                  : AtgColors.border),
          width: featured ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            child: Column(
              children: [
                Icon(icon, color: color, size: 28),
                const SizedBox(height: 8),
                Text(title,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: price,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                      const TextSpan(
                        text: '  so\'m/oy',
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: AtgColors.sub),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final f in features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(
                          f.$2 ? Icons.check : Icons.close,
                          size: 12,
                          color: f.$2 ? AtgColors.green : AtgColors.sub,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tr(f.$1),
                            style: TextStyle(
                              fontSize: 13.5,
                              color: f.$2
                                  ? null
                                  : AtgColors.sub,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: busy ? null : onPressed,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      onPressed == null ? null : color,
                  disabledBackgroundColor:
                      Theme.of(context).dividerColor,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  busy ? tr('Yuklanmoqda...') : buttonLabel,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: OutlinedButton.icon(
        onPressed: busy ? null : onPressed,
        icon: Icon(icon, size: 15),
        label: Text(busy ? tr('Yuklanmoqda...') : label),
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? AtgColors.primary : null,
          side: BorderSide(
            color: active
                ? AtgColors.primary
                : Theme.of(context).dividerColor,
          ),
          backgroundColor: active ? AtgColors.primary.withValues(alpha: 0.08) : null,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
