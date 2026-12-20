import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/season.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Web `view-settings` — shaxsiy ma'lumotlar, parol, bildirishnomalar,
/// ko'rinish, rol/reja va xavfli zona.
class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key});

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _name = TextEditingController();
  final _oldPass = TextEditingController();
  final _newPass = TextEditingController();
  final _confirmPass = TextEditingController();

  bool _busy = false;
  String? _nameError;
  String? _passError;

  bool _diagBusy = false;
  bool _diagDone = false;
  final List<String> _diagLines = [];

  @override
  void initState() {
    super.initState();
    _name.text = appState.user?.name ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _oldPass.dispose();
    _newPass.dispose();
    _confirmPass.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  /// Server va ma'lumot holatini ko'rsatadi (nima yuklanmayotganini bilish uchun).
  Future<void> _runDiagnostics() async {
    setState(() {
      _diagBusy = true;
      _diagDone = true;
      _diagLines
        ..clear()
        ..add('Server: ${appState.serverUrl}');
    });
    final lines = <String>[];
    try {
      await appState.api.ping();
      lines.add('Ping: OK');
    } on ApiException catch (e) {
      lines.add('Ping xato: ${e.message}');
    }
    final user = appState.user;
    if (user != null) {
      lines.add('Hisob: ${user.name} (${user.email ?? user.phone ?? '-'})');
      lines.add('Reja: ${user.planLabel}');
      lines.add('Kredit: ${user.credits}');
    }
    try {
      final tests = await appState.fetchTests();
      final done = tests.where((t) => t.isDone).length;
      lines.add('Testlar: ${tests.length} ta ($done ta topshirilgan)');
      final questions = tests.fold<int>(0, (s, t) => s + t.questionCount);
      lines.add('Savollar: $questions ta');
    } on ApiException catch (e) {
      lines.add('Testlar xato: ${e.message}');
      if (e.statusCode != null) {
        lines.add('Kod: ${e.statusCode}');
      }
    }
    try {
      final notifications = await appState.fetchNotifications();
      lines.add('Bildirishnomalar: ${notifications.length} ta');
    } on ApiException catch (e) {
      lines.add('Bildirishnomalar xato: ${e.message}');
    }
    if (mounted) {
      setState(() {
        _diagBusy = false;
        _diagLines.addAll(lines);
      });
    }
  }

  String? get _avatarUrl {
    final raw = appState.user?.avatarUrl;
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return raw.startsWith('http') ? raw : '${appState.serverUrl}/$raw';
  }

  Future<void> _pickAvatar() async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) {
      return;
    }
    final length = file.lengthSync() ?? await file.length() ?? 0;
    if (length > 3 * 1024 * 1024) {
      if (mounted) {
        showSnack(context, 'Rasm hajmi 3MB dan oshmasligi kerak');
      }
      return;
    }
    final bytes = await file.readAsBytes();
    await _run(() async {
      await appState.uploadAvatar(bytes, file.name);
      if (mounted) {
        showSnack(context, 'Profil rasmi yangilandi');
      }
    });
  }

  Future<void> _removeAvatar() async {
    await _run(() async {
      await appState.deleteAvatar();
      if (mounted) {
        showSnack(context, 'Profil rasmi o\'chirildi');
      }
    });
  }

  Future<void> _saveProfile() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Ism bo\'sh bo\'lmasin');
      return;
    }
    setState(() => _nameError = null);
    await _run(() async {
      await appState.updateProfile({'name': name});
      if (mounted) {
        showSnack(context, 'Profil yangilandi');
      }
    });
  }

  Future<void> _changePassword() async {
    if (_newPass.text.length < 6) {
      setState(() => _passError = 'Yangi parol kamida 6 ta belgi');
      return;
    }
    if (_newPass.text != _confirmPass.text) {
      setState(() => _passError = 'Parollar mos kelmadi');
      return;
    }
    setState(() => _passError = null);
    await _run(() async {
      await appState.changePassword(
        oldPassword: _oldPass.text,
        newPassword: _newPass.text,
        confirmPassword: _confirmPass.text,
      );
      _oldPass.clear();
      _newPass.clear();
      _confirmPass.clear();
      if (mounted) {
        showSnack(context, 'Parol yangilandi');
      }
    });
  }

  Future<void> _switchPlan(String plan, String label) async {
    final ok = await confirmDialog(
      context,
      title: tr('Rejani almashtirish'),
      message: '$label ${tr('rejasiga o\'tasizmi?')}',
      okText: tr('Ha'),
    );
    if (!ok) {
      return;
    }
    await _run(() async {
      await appState.switchPlan(plan);
      if (mounted) {
        showSnack(context, '${tr('Reja')}: $label');
      }
    });
  }

  Future<void> _logout() async {
    final ok = await confirmDialog(
      context,
      title: tr('Chiqish'),
      message: tr('Hisobdan chiqmoqchimisiz?'),
      okText: tr('Chiqish'),
    );
    if (ok) {
      await _run(appState.logout);
    }
  }

  Future<void> _deleteAccount() async {
    final ok = await confirmDialog(
      context,
      title: tr('Hisobni o\'chirish'),
      message: tr('Barcha testlar va natijalar o\'chib ketadi. Davom etasizmi?'),
      okText: tr('O\'chirish'),
    );
    if (ok) {
      await _run(appState.deleteAccount);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = appState.user;
    if (user == null) {
      return const SizedBox.shrink();
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // Shaxsiy ma'lumotlar
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                  title: tr('Shaxsiy ma\'lumotlar'),
                  icon: Icons.edit_outlined),
              const SizedBox(height: 16),
              Row(
                children: [
                  UserAvatar(name: user.name, url: _avatarUrl, size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Profil rasmi: JPG, PNG, WEBP yoki GIF. Maksimal 3MB.'),
                          style: const TextStyle(
                              fontSize: 12.5, color: AtgColors.sub),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _busy ? null : _pickAvatar,
                              icon: const Icon(Icons.camera_alt_outlined,
                                  size: 15),
                              label: Text(tr('Rasm yuklash')),
                            ),
                            if (_avatarUrl != null)
                              OutlinedButton.icon(
                                onPressed: _busy ? null : _removeAvatar,
                                icon: const Icon(Icons.delete_outline,
                                    size: 15),
                                label: Text(tr('O\'chirish')),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AtgColors.red,
                                  side: const BorderSide(
                                      color: Color(0xFFFECACA)),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _FieldLabel(tr('Ism')),
              TextField(
                controller: _name,
                decoration: InputDecoration(
                  hintText: 'Ismingiz',
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: 14),
              _FieldLabel(tr('Email')),
              TextFormField(
                initialValue: user.email ?? '',
                readOnly: true,
                decoration: const InputDecoration(hintText: 'Email'),
              ),
              const SizedBox(height: 14),
              _FieldLabel(tr('Telefon')),
              TextFormField(
                initialValue: user.phone ?? '',
                readOnly: true,
                decoration: const InputDecoration(hintText: 'Telefon'),
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: tr('Saqlash'),
                icon: Icons.save_outlined,
                height: 46,
                loading: _busy,
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Parol
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                  title: tr('Parolni o\'zgartirish'),
                  icon: Icons.lock_outline),
              const SizedBox(height: 16),
              _FieldLabel(tr('Joriy parol')),
              TextField(
                controller: _oldPass,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Joriy parol'),
              ),
              const SizedBox(height: 14),
              _FieldLabel(tr('Yangi parol')),
              TextField(
                controller: _newPass,
                obscureText: true,
                decoration: const InputDecoration(
                    hintText: 'Yangi parol (kamida 6 ta)'),
              ),
              const SizedBox(height: 14),
              _FieldLabel(tr('Parolni tasdiqlash')),
              TextField(
                controller: _confirmPass,
                obscureText: true,
                decoration: InputDecoration(
                    hintText: 'Parolni qaytadan kiriting',
                    errorText: _passError),
              ),
              const SizedBox(height: 18),
              GradientButton(
                label: tr('Parolni yangilash'),
                icon: Icons.key_outlined,
                height: 46,
                loading: _busy,
                onPressed: _changePassword,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Bildirishnomalar
        AppCard(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                  title: tr('Bildirishnomalar'),
                  icon: Icons.notifications_none),
              const SizedBox(height: 8),
              _ToggleRow(
                label: tr('Email bildirishnomalar'),
                value: user.notifEmail,
                onChanged: (v) =>
                    _run(() => appState.updateProfile({'notif_email': v})),
              ),
              _ToggleRow(
                label: tr('Test natijalari'),
                value: user.notifTest,
                onChanged: (v) =>
                    _run(() => appState.updateProfile({'notif_test': v})),
              ),
              _ToggleRow(
                label: tr('Yangiliklar'),
                value: user.notifNews,
                onChanged: (v) =>
                    _run(() => appState.updateProfile({'notif_news': v})),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Ko'rinish
        AppCard(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                  title: tr('Ko\'rinish'), icon: Icons.palette_outlined),
              const SizedBox(height: 8),
              _ToggleRow(
                label: tr('Qorong\'u rejim'),
                icon: Icons.dark_mode_outlined,
                value: appState.darkMode,
                onChanged: (v) => appState.setDarkMode(v),
              ),
              const SizedBox(height: 12),
              Text(tr('Mavsum temasi'),
                  style: const TextStyle(fontSize: 13, color: AtgColors.sub)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final season in AppSeason.values)
                    _SeasonButton(
                      season: season,
                      active: appState.season == season,
                      onTap: () => appState.setSeason(season),
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Til
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(title: tr('Til'), icon: Icons.language),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final lang in AppLang.values) ...[
                    if (lang != AppLang.values.first) const SizedBox(width: 10),
                    Expanded(
                      child: _LangButton(
                        lang: lang,
                        active: appState.language == lang,
                        onTap: () => appState.setLanguage(lang),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Rol / reja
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
                    active: user.plan.startsWith('teacher'),
                    onPressed: () => _switchPlan('teacher', 'O\'qituvchi'),
                  ),
                  _RoleButton(
                    label: tr('O\'quvchi bo\'lish'),
                    active: user.plan.startsWith('student'),
                    onPressed: () => _switchPlan('student', 'O\'quvchi'),
                  ),
                  _RoleButton(
                    label: tr('Bepulga o\'tish'),
                    active: user.plan == 'free',
                    onPressed: () => _switchPlan('free', 'Bepul'),
                  ),
                ],
              ),
            ],
          ),
        ),
                const SizedBox(height: 16),

        // Diagnostika: server va ma'lumot holati
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHead(
                  title: tr('Ma\'lumot holati'),
                  icon: Icons.monitor_heart_outlined),
              const SizedBox(height: 8),
              Text(
                tr('Server qaytarayotgan ma\'lumotni tekshiradi'),
                style: const TextStyle(fontSize: 13, color: AtgColors.sub),
              ),
              if (_diagDone) ...[
                const SizedBox(height: 12),
                for (final line in _diagLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(line, style: const TextStyle(fontSize: 12.5)),
                  ),
              ],
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _diagBusy ? null : _runDiagnostics,
                child: Text(_diagBusy
                    ? tr('Tekshirilmoqda...')
                    : tr('Tekshirish')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Xavfli zona
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AtgColors.redSoft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFECACA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_outlined,
                      size: 16, color: AtgColors.red),
                  const SizedBox(width: 8),
                  Text(tr('Xavfli zona'),
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AtgColors.red)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                tr('Hisobingizni o\'chirish — bu amal qaytarib bo\'lmaydi.'),
                style: const TextStyle(fontSize: 13, color: AtgColors.sub),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 46,
                child: FilledButton.icon(
                  onPressed: _busy ? null : _deleteAccount,
                  style: FilledButton.styleFrom(
                    backgroundColor: AtgColors.red,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.delete_outline, size: 17),
                  label: Text(tr('Hisobni o\'chirish'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        OutlinedButton.icon(
          onPressed: _busy ? null : _logout,
          icon: const Icon(Icons.logout, size: 18),
          label: Text(tr('Chiqish')),
          style: OutlinedButton.styleFrom(
            foregroundColor: AtgColors.primary,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }
}

class _SeasonButton extends StatelessWidget {
  const _SeasonButton({
    required this.season,
    required this.active,
    required this.onTap,
  });

  final AppSeason season;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: active
          ? AtgColors.soft(AtgColors.primary, dark)
          : (dark ? AtgColors.darkCard : const Color(0xFFF7F8FC)),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: active ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active
                  ? AtgColors.primary
                  : (dark ? AtgColors.darkBorder : AtgColors.border),
              width: active ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(season.style.icon,
                  size: 16,
                  color: active
                      ? AtgColors.primary
                      : (dark ? AtgColors.darkSub : AtgColors.sub)),
              const SizedBox(width: 8),
              Text(
                season.localized(appState.language),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active
                      ? AtgColors.primary
                      : (dark ? AtgColors.darkText : AtgColors.text),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangButton extends StatelessWidget {
  const _LangButton({
    required this.lang,
    required this.active,
    required this.onTap,
  });

  final AppLang lang;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: active
          ? AtgColors.soft(AtgColors.primary, dark)
          : (dark ? AtgColors.darkCard : const Color(0xFFF7F8FC)),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: active ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? AtgColors.primary
                  : (dark ? AtgColors.darkBorder : AtgColors.border),
              width: active ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(I18n.flags[lang]!, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 6),
              Text(
                I18n.labels[lang]!,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: active ? AtgColors.primary : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.icon,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF1F2230) : const Color(0xFFF7F8FC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: AtgColors.sub),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 13.5)),
            ),
            Switch(
              value: value,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}

class _RoleButton extends StatelessWidget {
  const _RoleButton({
    required this.label,
    required this.active,
    required this.onPressed,
  });

  final String label;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: OutlinedButton(
        onPressed: active ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: active ? AtgColors.primary : null,
          side: BorderSide(
            color: active ? AtgColors.primary : Theme.of(context).dividerColor,
          ),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(active ? tr('Hozirgi reja') : label),
      ),
    );
  }
}
