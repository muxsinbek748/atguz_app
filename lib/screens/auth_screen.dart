import 'package:material_ui/material_ui.dart';

import 'package:url_launcher/url_launcher.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

/// Kirish / ro'yxatdan o'tish sahifasi (web `auth` sahifasi bilan bir xil).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();

  bool _registerMode = false;
  bool _phoneMode = true;
  bool _remember = false;
  bool _terms = false;
  bool _showPassword = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _password2.dispose();
    super.dispose();
  }

  String get _phoneFull {
    final digits = _phone.text.replaceAll(RegExp(r'[^0-9]'), '');
    return '+998$digits';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _error = null);

    if (_registerMode) {
      if (_name.text.trim().isEmpty) {
        setState(() => _error = tr('Ismingizni kiriting'));
        return;
      }
      if (_phoneMode && _phoneFull.length != 13) {
        setState(() => _error = tr('Telefon raqamini to\'liq kiriting'));
        return;
      }
      if (!_phoneMode && !_email.text.contains('@')) {
        setState(() => _error = tr('Email manzilini to\'g\'ri kiriting'));
        return;
      }
      if (_password.text.length < 6) {
        setState(() => _error = tr('Parol kamida 6 ta belgidan iborat bo\'lishi kerak'));
        return;
      }
      if (_password2.text != _password.text) {
        setState(() => _error = tr('Parollar mos emas'));
        return;
      }
      if (!_terms) {
        setState(() => _error = tr('Shartlarni qabul qiling'));
        return;
      }
    } else {
      if (_phoneMode && _phoneFull.length != 13) {
        setState(() => _error = tr('Telefon raqamini to\'liq kiriting'));
        return;
      }
      if (!_phoneMode && _email.text.trim().isEmpty) {
        setState(() => _error = tr('Email manzilini to\'g\'ri kiriting'));
        return;
      }
      if (_password.text.length < 6) {
        setState(() => _error = tr('Parol kamida 6 ta belgidan iborat bo\'lishi kerak'));
        return;
      }
    }

    setState(() => _loading = true);

    try {
      if (_registerMode) {
        await appState.register(
          name: _name.text,
          byPhone: _phoneMode,
          email: _email.text,
          phone: _phoneFull,
          password: _password.text,
        );
      } else {
        await appState.login(
          login: _phoneMode ? _phoneFull : _email.text,
          password: _password.text,
          byPhone: _phoneMode,
          remember: _remember,
        );
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openWeb(String path) async {
    final uri = Uri.parse('${appState.serverUrl}$path');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  InputDecoration _field(String label, IconData icon, {String? hint}) {
    return InputDecoration(
      labelText: tr(label),
      hintText: hint,
      prefixIcon: Icon(icon, size: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Brand(),
                  const SizedBox(height: 24),
                  AppCard(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _LanguageBar(
                          lang: appState.language,
                          onChanged: (value) {
                            appState.setLanguage(value);
                            setState(() {});
                          },
                        ),
                        const SizedBox(height: 18),
                        _MainTabs(
                          registerMode: _registerMode,
                          onChanged: (value) => setState(() {
                            _registerMode = value;
                            _error = null;
                          }),
                        ),
                        const SizedBox(height: 16),
                        _MethodTabs(
                          phoneMode: _phoneMode,
                          onChanged: (value) => setState(() {
                            _phoneMode = value;
                            _error = null;
                          }),
                        ),
                        const SizedBox(height: 18),
                        if (_registerMode) ...[
                          TextField(
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            decoration: _field(
                              'To\'liq ism',
                              Icons.person_outline,
                              hint: tr('Ismingizni kiriting'),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (_phoneMode)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(horizontal: 14),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: AtgColors.bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AtgColors.border),
                                ),
                                child: const Text(
                                  '+998',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _phone,
                                  keyboardType: TextInputType.phone,
                                  textInputAction: TextInputAction.next,
                                  decoration: _field(
                                    'Telefon raqami',
                                    Icons.phone_outlined,
                                    hint: '90 123 45 67',
                                  ),
                                ),
                              ),
                            ],
                          )
                        else
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            decoration: _field(
                              'Email',
                              Icons.alternate_email,
                              hint: 'email@misol.com',
                            ),
                          ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _password,
                          obscureText: !_showPassword,
                          onSubmitted: (_) => _submit(),
                          decoration: InputDecoration(
                            labelText: tr('Parol'),
                            hintText: _registerMode
                                ? tr('Kamida 6 ta belgi')
                                : tr('Parolni kiriting'),
                            prefixIcon: const Icon(Icons.lock_outline, size: 20),
                            suffixIcon: IconButton(
                              onPressed: () =>
                                  setState(() => _showPassword = !_showPassword),
                              icon: Icon(
                                _showPassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        if (_registerMode) ...[
                          const SizedBox(height: 8),
                          _StrengthBar(value: _password.text.length),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _password2,
                            obscureText: !_showPassword,
                            onSubmitted: (_) => _submit(),
                            decoration: _field(
                              'Parolni tasdiqlang',
                              Icons.lock_outline,
                              hint: tr('Parolni qaytadan kiriting'),
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: const TextStyle(
                                color: AtgColors.red, fontSize: 13),
                          ),
                        ],
                        const SizedBox(height: 8),
                        if (_registerMode)
                          _Check(
                            value: _terms,
                            onChanged: (v) => setState(() => _terms = v),
                            label: tr('Shartlarni qabul qilaman'),
                          )
                        else
                          _Check(
                            value: _remember,
                            onChanged: (v) => setState(() => _remember = v),
                            label: tr('Meni eslab qol'),
                          ),
                        const SizedBox(height: 14),
                        GradientButton(
                          label: _registerMode
                              ? tr('Ro\'yxatdan o\'tish')
                              : tr('Kirish'),
                          icon: _registerMode
                              ? Icons.person_add_alt
                              : Icons.login,
                          loading: _loading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => _openWeb('/admin'),
                        child: Text(tr('Admin panel'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                      TextButton(
                        onPressed: () => _openWeb('/teacher'),
                        child: Text(tr('O\'qituvchi paneli'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ],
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

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          'assets/icon/icon.png',
          width: 84,
          height: 84,
          filterQuality: FilterQuality.high,
        ),
        const SizedBox(height: 10),
        Text(
          tr('Kirish'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(
          tr('AI yordamida test yarating va bilimingizni sinang'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 13, color: AtgColors.sub),
        ),
      ],
    );
  }
}

/// Web `auth-tabs`: Kirish | Ro'yxatdan o'tish.
class _MainTabs extends StatelessWidget {
  const _MainTabs({required this.registerMode, required this.onChanged});

  final bool registerMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF0F7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _tab(
            label: tr('Kirish'),
            icon: Icons.login,
            active: !registerMode,
            onTap: () => onChanged(false),
          ),
          _tab(
            label: tr("Ro'yxatdan o'tish"),
            icon: Icons.person_add_alt,
            active: registerMode,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: active ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: active ? navGradient : null,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? const [
                    BoxShadow(
                      color: Color(0x405B5BF0),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15, color: active ? Colors.white : AtgColors.sub),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: active ? Colors.white : AtgColors.sub,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Web `type-tabs`: Telefon | Email.
class _MethodTabs extends StatelessWidget {
  const _MethodTabs({required this.phoneMode, required this.onChanged});

  final bool phoneMode;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6FB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AtgColors.border),
      ),
      child: Row(
        children: [
          _tab(
            label: tr('Telefon'),
            icon: Icons.phone_outlined,
            active: phoneMode,
            onTap: () => onChanged(true),
          ),
          _tab(
            label: 'Email',
            icon: Icons.mail_outline,
            active: !phoneMode,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }

  Widget _tab({
    required String label,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: active ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
            border: Border(
              bottom: BorderSide(
                color: active ? AtgColors.primary : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 15,
                  color: active ? AtgColors.primary : AtgColors.sub),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: active ? AtgColors.primaryDeep : AtgColors.sub,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// UZ / RU / EN til tanlovi.
class _LanguageBar extends StatelessWidget {
  const _LanguageBar({required this.lang, required this.onChanged});

  final AppLang lang;
  final ValueChanged<AppLang> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final item in AppLang.values) ...[
          _LangChip(
            label: '${I18n.flags[item]} ${item.name.toUpperCase()}',
            active: lang == item,
            onTap: () => onChanged(item),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _LangChip extends StatelessWidget {
  const _LangChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AtgColors.indigoSoft : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? AtgColors.primary : AtgColors.border,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: active ? AtgColors.primaryDeep : AtgColors.sub,
          ),
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Checkbox(
              value: value,
              onChanged: (v) => onChanged(v ?? false),
              visualDensity: VisualDensity.compact,
            ),
            Expanded(
              child: Text(label, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Parol uzunligini ko'rsatuvchi yupqa chiziq (web kabi).
class _StrengthBar extends StatelessWidget {
  const _StrengthBar({required this.value});

  final int value;

  @override
  Widget build(BuildContext context) {
    final progress = (value / 12).clamp(0.0, 1.0);
    final color = progress < 0.34
        ? AtgColors.red
        : progress < 0.67
            ? AtgColors.orange
            : AtgColors.green;
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: LinearProgressIndicator(
        value: progress,
        minHeight: 5,
        backgroundColor: AtgColors.border,
        valueColor: AlwaysStoppedAnimation<Color>(color),
      ),
    );
  }
}
