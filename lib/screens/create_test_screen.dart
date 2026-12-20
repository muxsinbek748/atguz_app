import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../widgets/common.dart';

const _subjects = [
  'Matematika',
  'Fizika',
  'Kimyo',
  'Biologiya',
  'Informatika va axborot texnologiyalari',
  'Geografiya',
  'Ona tili va adabiyot',
  'O\'zbek tili',
  'Tarix',
  'Ingliz tili',
  'Rus tili',
  'Huquqshunoslik',
  'Boshlang\'ich ta\'lim',
  'Musiqa madaniyati',
];

class CreateTestScreen extends StatefulWidget {
  const CreateTestScreen({super.key, this.embedded = false, this.onCreated});

  /// `true` bo'lsa, alohida sahifa emas — panel sifatida ko'rsatiladi.
  final bool embedded;
  final VoidCallback? onCreated;

  @override
  State<CreateTestScreen> createState() => _CreateTestScreenState();
}

class _CreateTestScreenState extends State<CreateTestScreen> {
  final _nameController = TextEditingController();
  final _textController = TextEditingController();

  String? _subject = _subjects.first;
  String _difficulty = 'orta';
  int _questionCount = 20;
  bool _loading = false;
  String? _error;

  bool _mc = true;
  bool _tf = false;
  bool _short = false;
  bool _match = false;

  bool _aiImagesOn = false;
  int _imageCount = 5;
  String? _imgProgress;

  static const _creditsPerTest = 5;

  @override
  void dispose() {
    _nameController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Map<String, bool> get _types =>
      {'mc': _mc, 'tf': _tf, 'short': _short, 'match': _match};

  String get _typeLabels {
    final labels = <String>[];
    if (_mc) labels.add('Test (variantli)');
    if (_tf) labels.add('To\'g\'ri / Noto\'g\'ri');
    if (_short) labels.add('Qisqa javob');
    if (_match) labels.add('Moslashtirish');
    return labels.join(', ');
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final subject = _subject;
    if (subject == null) {
      setState(() => _error = 'Fan yoki mavzuni tanlang');
      return;
    }
    if (!_mc && !_tf && !_short && !_match) {
      setState(() => _error = 'Kamida bitta savol turini tanlang');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final name = _nameController.text.trim().isEmpty
        ? '$subject Test'
        : _nameController.text.trim();
    final user = appState.user;
    final premium = user?.isPremium == true;

    try {
      // Kunlik limit
      final limit = await appState.dailyLimit();
      final remaining = (limit['remaining'] as num?)?.toInt() ?? 999;
      if (!premium && remaining <= 0) {
        throw ApiException('Kunlik test limiti tugadi. Ertaga qayta urinib ko\'ring.');
      }

      // Kredit holati
      final creditsInfo = await appState.creditsInfo();
      if (!premium) {
        if (creditsInfo['isBlocked'] == true) {
          throw ApiException('Hisobingiz bloklangan. Kreditlar tugagan.');
        }
        final credits = (creditsInfo['credits'] as num?)?.toInt() ?? 0;
        if (credits < _creditsPerTest) {
          throw ApiException('Kreditlar tugadi! Bloklandingiz.');
        }
      }

      setState(() {});

      // AI rasmli savollar: avval rasmlarni ketma-ket yaratamiz.
      final images = <String>[];
      if (_aiImagesOn) {
        final limit = await appState.imageLimit();
        final remaining = (limit['remaining'] as num?)?.toInt() ?? 0;
        final allowed = (limit['limit'] as num?)?.toInt() ?? 0;
        if (allowed == 0) {
          throw ApiException(
              'Rasmli testlar Premium rejada mavjud. Premium ga o\'ting.');
        }
        if (remaining <= 0) {
          throw ApiException('Kunlik rasmli test limiti tugadi ($allowed ta).');
        }
        final total = _imageCount > _questionCount ? _questionCount : _imageCount;
        for (var i = 1; i <= total; i++) {
          setState(() => _imgProgress = 'Rasm yaratilmoqda: $i/$total');
          try {
            final image = await appState.generateImage(
              subject: subject,
              index: i,
              total: total,
            );
            if (image != null && image.isNotEmpty) {
              images.add(image);
            }
          } on ApiException {
            // Bitta rasm chiqmasa — qolganini davom ettiramiz.
          }
        }
        setState(() => _imgProgress = null);
        if (images.isEmpty) {
          throw ApiException('AI rasm yarata olmadi. Qayta urinib ko\'ring.');
        }
      }

      Map<String, dynamic> generated;
      List<Map<String, dynamic>> questions;
      bool aiGenerated = true;

      try {
        generated = await appState.generateTest({
          'subject': subject,
          'difficulty': _difficulty,
          'questionCount': _questionCount,
          'types': _typeLabels,
          'text': _textController.text,
          'name': name,
          'images': images,
        });
        final raw = (generated['questions'] as List?) ?? const [];
        questions = raw
            .whereType<Map>()
            .map((q) => Map<String, dynamic>.from(q))
            .toList();
        if (questions.isEmpty) {
          throw ApiException('AI savollar qaytarmadi');
        }
      } on ApiException catch (e) {
        // Web versiya kabi: AI ishlamasa demo savollar bilan saqlaymiz.
        questions = _demoQuestions(_questionCount, subject);
        aiGenerated = false;
        if (!mounted) {
          return;
        }
        showSnack(context, 'AI xatosi: ${e.message}. Demo savollar saqlandi.');
      }

      // Demo testda kredit sarflanmaydi va kunlik limitga kirmaydi
      // (web versiya kabi: AI xato bo'lsa kredit YONMAYDI).
      if (aiGenerated && !premium) {
        try {
          await appState.useCredit();
        } on ApiException catch (_) {
          // Kredit ayirishda xato bo'lsa ham test saqlanadi.
        }
      }
      if (aiGenerated) {
        await appState.incrementDailyTests();
      }

      final id = await appState.createTest({
        'name': name,
        'subject': subject,
        'difficulty': _difficulty,
        'questionCount': questions.length,
        'questionTypes': _types,
        'text': _textController.text,
        'questions': questions,
        'aiGenerated': aiGenerated,
        'images': images,
      });

      await appState.addNotification(
        aiGenerated ? 'Test yaratildi' : 'Demo test yaratildi',
        '$name (${questions.length} savol)',
        icon: aiGenerated ? 'fa-solid fa-circle-check' : 'fa-solid fa-triangle-exclamation',
      );
      await appState.refreshProfile();

      if (!mounted) {
        return;
      }
      showSnack(context, 'Test saqlandi (#$id)');
      if (widget.embedded) {
        _nameController.clear();
        _textController.clear();
        widget.onCreated?.call();
      } else {
        Navigator.pop(context, true);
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

  /// AI ishlamaganda ishlatiladigan oddiy savollar.
  List<Map<String, dynamic>> _demoQuestions(int count, String subject) {
    final out = <Map<String, dynamic>>[];
    final enabled = <String>[
      if (_mc) 'mc',
      if (_tf) 'tf',
      if (_short) 'short',
      if (_match) 'match',
    ];
    for (var i = 0; i < count; i++) {
      final type = enabled[i % enabled.length];
      switch (type) {
        case 'tf':
          out.add({
            'type': 'tf',
            'q': '$subject bo\'yicha ${i + 1}-savol: bu fikr to\'g\'rimi?',
            'correct': i.isEven ? 'To\'g\'ri' : 'Noto\'g\'ri',
            'explanation': 'Demo savol',
          });
        case 'short':
          out.add({
            'type': 'short',
            'q': '$subject fanining asosiy tushunchasini yozing (${i + 1}).',
            'correct': 'Javob',
            'explanation': 'Demo savol',
          });
        case 'match':
          out.add({
            'type': 'match',
            'q': '$subject bo\'yicha juftliklarni moslashtiring (${i + 1}).',
            'pairs': [
              {'left': 'Tushuncha A', 'right': 'Izoh 1'},
              {'left': 'Tushuncha B', 'right': 'Izoh 2'},
            ],
            'explanation': 'Demo savol',
          });
        default:
          out.add({
            'type': 'mc',
            'q': '$subject bo\'yicha ${i + 1}-savol?',
            'options': ['Javob 1', 'Javob 2', 'Javob 3', 'Javob 4'],
            'correct': 'Javob 1',
            'explanation': 'Demo savol',
          });
      }
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final body = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AppCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 18, color: AtgColors.primary),
                      const SizedBox(width: 8),
                      Text(tr('Yangi test yaratish'),
                          style: const TextStyle(
                              fontSize: 19, fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr('Test ma\'lumotlarini kiriting va AI ga topshiring.'),
                    style: const TextStyle(
                        fontSize: 13, color: AtgColors.sub),
                  ),
                  const SizedBox(height: 20),
                Text(tr('Fan / Mavzu'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _subject,
                  isExpanded: true,
                  items: _subjects
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (value) => setState(() => _subject = value),
                ),
                const SizedBox(height: 16),
                Text(tr('Qiyinchilik darajasi'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                        value: 'oson', label: Text(tr('Oson'))),
                    ButtonSegment(
                        value: 'orta', label: Text(tr('O\'rta'))),
                    ButtonSegment(
                        value: 'qiyin', label: Text(tr('Qiyin'))),
                  ],
                  selected: {_difficulty},
                  onSelectionChanged: (value) =>
                      setState(() => _difficulty = value.first),
                ),
                const SizedBox(height: 16),
                Text(tr('Savollar soni'),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButton<int>(
                        value: const [5, 10, 15, 20, 25, 30, 40, 50, 60, 80, 100]
                            .contains(_questionCount)
                            ? _questionCount
                            : null,
                        hint: const Text('Tez tanlash'),
                        isExpanded: true,
                        items: const [5, 10, 15, 20, 25, 30, 40, 50, 60, 80, 100]
                            .map((n) => DropdownMenuItem<int>(
                                  value: n,
                                  child: Text('$n ta savol'),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _questionCount = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StepperButton(
                      icon: Icons.remove,
                      onPressed: _questionCount > 1
                          ? () => setState(() => _questionCount--)
                          : null,
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '$_questionCount',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AtgColors.primary,
                        ),
                      ),
                    ),
                    _StepperButton(
                      icon: Icons.add,
                      onPressed: _questionCount < 100
                          ? () => setState(() => _questionCount++)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(tr('Savol turi'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilterChip(
                      label: Text(tr('Test (variantli)')),
                      selected: _mc,
                      onSelected: (v) => setState(() => _mc = v),
                    ),
                    FilterChip(
                      label: Text(tr('To\'g\'ri / Noto\'g\'ri')),
                      selected: _tf,
                      onSelected: (v) => setState(() => _tf = v),
                    ),
                    FilterChip(
                      label: Text(tr('Qisqa javob')),
                      selected: _short,
                      onSelected: (v) => setState(() => _short = v),
                    ),
                    FilterChip(
                      label: Text(tr('Moslashtirish')),
                      selected: _match,
                      onSelected: (v) => setState(() => _match = v),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(tr('Matn (ixtiyoriy)'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  tr('AI shu matn asosida savollar yaratadi.'),
                  style: const TextStyle(
                      fontSize: 12, color: AtgColors.sub),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _textController,
                  maxLines: 5,
                  maxLength: 5000,
                  decoration: InputDecoration(
                    hintText: tr('Matnni shu yerga kiriting...'),
                  ),
                ),
                const SizedBox(height: 4),
                Text(tr('Test nomi'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    hintText: tr('Masalan: Ingliz tili - Grammar Test'),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: const TextStyle(color: AtgColors.red, fontSize: 13)),
                ],
                const SizedBox(height: 8),
                Text(tr('Rasm bilan savollar (AI)'),
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 13)),
                const SizedBox(height: 4),
                Text(
                  tr('Yoqilsa, AI savollarga mos rasmlar yaratadi. Rasm yuklash shart emas.'),
                  style: const TextStyle(
                      fontSize: 12, color: AtgColors.sub),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(tr('AI rasm yaratish'),
                      style: const TextStyle(fontSize: 13.5)),
                  value: _aiImagesOn,
                  onChanged: (v) => setState(() => _aiImagesOn = v),
                ),
                if (_aiImagesOn)
                  DropdownButtonFormField<int>(
                    initialValue: _imageCount,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: tr('Nechta savol rasmli bo\'lsin?'),
                    ),
                    items: const [5, 10, 20, 45]
                        .map((n) => DropdownMenuItem(
                            value: n, child: Text('$n')))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _imageCount = value ?? 5),
                  ),
                const SizedBox(height: 18),
                GradientButton(
                  label: _imgProgress ??
                      (_loading
                          ? tr('AI test yaratyapti...')
                          : tr('AI ga topshirish')),
                  icon: Icons.auto_awesome,
                  loading: _loading,
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                Text(
                  tr('Har bir test uchun 5 kredit sarflanadi. AI ishlamasa demo savollar saqlanadi.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 11.5, color: AtgColors.sub),
                ),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return body;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Yangi test yaratish')),
      body: body,
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 38,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
