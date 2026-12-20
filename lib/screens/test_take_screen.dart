import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/app_state.dart';
import '../core/i18n.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../widgets/common.dart';

class TestTakeScreen extends StatefulWidget {
  const TestTakeScreen({super.key, required this.testId});

  final int testId;

  @override
  State<TestTakeScreen> createState() => _TestTakeScreenState();
}

class _TestTakeScreenState extends State<TestTakeScreen> {
  TestItem? _test;
  bool _loading = true;
  bool _submitting = false;
  bool _taking = false;
  String? _error;

  int _current = 0;
  final Map<int, String> _singleAnswers = {};
  final Map<int, Map<String, String>> _matchAnswers = {};
  final Map<int, TextEditingController> _shortControllers = {};

  Map<String, dynamic>? _result;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _shortControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final test = await appState.fetchTest(widget.testId);
      if (!mounted) {
        return;
      }
      setState(() {
        _test = test;
        _taking = !test.isDone;
        _current = 0;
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

  void _startRetake() {
    setState(() {
      _result = null;
      _taking = true;
      _current = 0;
      _singleAnswers.clear();
      _matchAnswers.clear();
      for (final c in _shortControllers.values) {
        c.dispose();
      }
      _shortControllers.clear();
    });
  }

  int _answeredCount() {
    var count = 0;
    final questions = _test?.questions ?? const [];
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final type = (q['type'] as String?) ?? 'mc';
      if (type == 'match') {
        final map = _matchAnswers[i];
        if (map != null && map.isNotEmpty && map.values.every((v) => v.isNotEmpty)) {
          count++;
        }
      } else if (type == 'short') {
        final text = _shortControllers[i]?.text.trim() ?? '';
        if (text.isNotEmpty) {
          count++;
        }
      } else if ((_singleAnswers[i] ?? '').isNotEmpty) {
        count++;
      }
    }
    return count;
  }

  Future<void> _submit() async {
    final test = _test;
    if (test == null) {
      return;
    }
    final questions = test.questions;
    final answered = _answeredCount();
    if (answered < questions.length) {
      final ok = await confirmDialog(
        context,
        title: tr('Testni topshirish'),
        message: '${questions.length - answered} '
            '${tr('savol javobsiz qoldi. Baribir topshirilsinmi?')}',
        okText: tr('Topshirish'),
      );
      if (!ok) {
        return;
      }
    }

    setState(() => _submitting = true);
    try {
      final userAnswers = <String, dynamic>{};
      for (var i = 0; i < questions.length; i++) {
        final type = (questions[i]['type'] as String?) ?? 'mc';
        if (type == 'match') {
          userAnswers['$i'] = _matchAnswers[i] ?? <String, String>{};
        } else if (type == 'short') {
          userAnswers['$i'] = _shortControllers[i]?.text.trim() ?? '';
        } else {
          userAnswers['$i'] = _singleAnswers[i] ?? '';
        }
      }
      final result = await appState.submitTest(test.id, userAnswers);
      await appState.addNotification(
        'Test topshirildi',
        '${test.name}: ${result['score']}%',
        icon: 'fa-solid fa-circle-check',
      );
      final fresh = await appState.fetchTest(test.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        _test = fresh;
        _taking = false;
      });
    } on ApiException catch (e) {
      if (mounted) {
        showSnack(context, e.message);
      }
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  /// AI savollari `question`, demo savollar `q` kalitini ishlatadi.
  String _questionText(Map<String, dynamic> q) =>
      (q['q'] as String?) ?? (q['question'] as String?) ?? '';

  String _typeLabel(String type) => switch (type) {
        'tf' => 'To\'g\'ri / Noto\'g\'ri',
        'short' => 'Qisqa javob',
        'match' => 'Moslashtirish',
        _ => 'Test',
      };

  @override
  Widget build(BuildContext context) {
    final test = _test;
    return Scaffold(
      appBar: AppBar(
        title: Text(test?.name ?? tr('Test ishlash'),
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        TextButton(
                            onPressed: _load, child: Text(tr('Qayta urinish'))),
                      ],
                    ),
                  ),
                )
              : test == null
                  ? const SizedBox.shrink()
                  : _taking
                      ? _buildTaking(test)
                      : _buildSummary(test),
    );
  }

  // ---------- Test ishlash ----------

  Widget _buildTaking(TestItem test) {
    final questions = test.questions;
    if (questions.isEmpty) {
      return EmptyView(
        icon: Icons.error_outline,
        title: tr('Savollar topilmadi'),
        text: tr('Bu test uchun savollar saqlanmagan.'),
      );
    }
    final q = questions[_current];
    final type = (q['type'] as String?) ?? 'mc';
    final progress = (_current + 1) / questions.length;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: AtgColors.primary.withValues(alpha: 0.12),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            children: [
              Text(
                'Savol ${_current + 1} / ${questions.length} • ${_typeLabel(type)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AtgColors.primary,
                ),
              ),
              const SizedBox(height: 10),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildImage(q),
                    Text(
                      _questionText(q),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAnswer(q, type, _current),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _current == 0
                        ? null
                        : () => setState(() => _current--),
                    icon: const Icon(Icons.arrow_back, size: 18),
                    label: Text(tr('Oldingi')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _current == questions.length - 1
                      ? GradientButton(
                          label: tr('Topshirish'),
                          icon: Icons.check,
                          loading: _submitting,
                          onPressed: _submit,
                        )
                      : GradientButton(
                          label: tr('Keyingi'),
                          icon: Icons.arrow_forward,
                          onPressed: () => setState(() => _current++),
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(Map<String, dynamic> q) {
    final index = (q['imageIndex'] as num?)?.toInt();
    final images = _test?.images;
    if (index == null || images == null || index < 1 || index > images.length) {
      return const SizedBox.shrink();
    }
    final data = images[index - 1];
    final comma = data.indexOf(',');
    if (comma <= 0) {
      return const SizedBox.shrink();
    }
    try {
      final bytes = base64Decode(data.substring(comma + 1));
      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(bytes, height: 180, fit: BoxFit.contain),
        ),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }

  Widget _buildAnswer(Map<String, dynamic> q, String type, int index) {
    if (type == 'tf') {
      return Column(
        children: ['To\'g\'ri', 'Noto\'g\'ri'].map((value) {
          final selected = _singleAnswers[index] == value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(
              label: value,
              selected: selected,
              onTap: () => setState(() => _singleAnswers[index] = value),
            ),
          );
        }).toList(),
      );
    }

    if (type == 'short') {
      final controller = _shortControllers.putIfAbsent(
        index,
        () => TextEditingController(text: _singleAnswers[index] ?? ''),
      );
      return TextField(
        controller: controller,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(hintText: tr('Javobingizni yozing')),
        onChanged: (value) => _singleAnswers[index] = value,
      );
    }

    if (type == 'match') {
      final pairs = ((q['pairs'] as List?) ?? const [])
          .whereType<Map>()
          .map((p) => {
                'left': '${p['left'] ?? ''}',
                'right': '${p['right'] ?? ''}',
              })
          .toList();
      if (pairs.isEmpty) {
        return Text(tr('Juftliklar yo\'q'));
      }
      final current = _matchAnswers.putIfAbsent(index, () => {});
      final rights = pairs.map((p) => p['right']!).toList();
      return Column(
        children: pairs.map((pair) {
          final left = pair['left']!;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(left, style: const TextStyle(fontSize: 13.5)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue:
                        (current[left]?.isEmpty ?? true) ? null : current[left],
                    isExpanded: true,
                    hint: Text(tr('Tanlang'),
                        style: const TextStyle(fontSize: 12)),
                    items: rights
                        .map((r) => DropdownMenuItem(
                              value: r,
                              child: Text(r,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (value) => setState(() {
                      if (value == null) {
                        current.remove(left);
                      } else {
                        current[left] = value;
                      }
                    }),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    }

    final options = ((q['options'] ?? q['opts']) as List? ?? const [])
        .map((o) => '$o')
        .toList();
    return Column(
      children: List.generate(options.length, (i) {
        final value = options[i];
        final letter = String.fromCharCode(65 + i);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _OptionTile(
            label: value,
            letter: letter,
            selected: _singleAnswers[index] == value,
            onTap: () => setState(() => _singleAnswers[index] = value),
          ),
        );
      }),
    );
  }

  // ---------- Natija va tahlil ----------

  Widget _buildSummary(TestItem test) {
    final result = _result;
    final score = (result?['score'] as num?)?.toInt() ?? test.score;
    final correct = (result?['correctCount'] as num?)?.toInt() ?? test.correctAnswers;
    final total = (result?['total'] as num?)?.toInt() ?? test.answeredQuestions;
    final wrong = (result?['wrongCount'] as num?)?.toInt() ?? (total - correct);
    final open = (result?['answersOpen'] as bool?) ?? test.answersOpen;
    final releaseAt = (result?['answersReleaseAt'] as num?)?.toInt() ??
        test.answersReleaseAt;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
      children: [
        AppCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Text(tr('NATIJA'),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 2,
                    color: AtgColors.sub,
                    fontWeight: FontWeight.w700,
                  )),
              const SizedBox(height: 8),
              ShaderMask(
                shaderCallback: (bounds) => brandGradient.createShader(bounds),
                child: Text(
                  '$score%',
                  style: const TextStyle(
                    fontSize: 58,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(_verdict(score),
                  style: const TextStyle(fontSize: 14, color: AtgColors.sub)),
              const SizedBox(height: 18),
              Row(
                children: [
                  _ResultStat(
                      label: tr('To\'g\'ri'),
                      value: '$correct',
                      color: AtgColors.green),
                  _ResultStat(
                      label: tr('Xato'), value: '$wrong', color: AtgColors.red),
                  _ResultStat(
                      label: tr('Jami'),
                      value: '$total',
                      color: AtgColors.primary),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (open)
          ..._buildReview(test)
        else
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const Icon(Icons.lock_clock, size: 34, color: AtgColors.primary),
                const SizedBox(height: 10),
                Text(tr('Javoblar hali yopiq'),
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                Text(
                  tr('To\'g\'ri javoblar va tahlil 2 soatdan keyin ochiladi.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13, color: AtgColors.sub),
                ),
                if (releaseAt != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AtgColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(formatTime(releaseAt)),
                  ),
                ],
              ],
            ),
          ),
        const SizedBox(height: 16),
        GradientButton(
          label: tr('Qayta ishlash'),
          icon: Icons.refresh,
          onPressed: _startRetake,
        ),
        const SizedBox(height: 10),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(tr('Testlar ro\'yxatiga qaytish')),
        ),
      ],
    );
  }

  String _verdict(int score) {
    if (score >= 90) return 'Ajoyib natija! 🏆';
    if (score >= 70) return 'Yaxshi natija! 👍';
    if (score >= 50) return 'O\'rtacha. Yana urinib ko\'ring.';
    return 'Ko\'proq mashq qilish kerak.';
  }

  List<Widget> _buildReview(TestItem test) {
    final questions = test.questions;
    final rawAnswers = test.userAnswers ?? answersFrom(_result?['userAnswers']);
    final answers = <String, dynamic>{};
    rawAnswers?.forEach((key, value) => answers[key] = value);

    return [
      SectionTitle(tr('Xatolar tahlili')),
      ...List.generate(questions.length, (i) {
        final q = questions[i];
        final type = (q['type'] as String?) ?? 'mc';
        final userAnswer = answers['$i'];
        final isCorrect = _isCorrect(type, q, userAnswer);
        final userText = _answerText(type, userAnswer);
        final correctText = _correctText(type, q);

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        '${i + 1}. ${_questionText(q)}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 13.5),
                      ),
                    ),
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: (isCorrect ? AtgColors.green : AtgColors.red)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isCorrect ? 'To\'g\'ri' : 'Xato',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isCorrect ? AtgColors.green : AtgColors.red,
                        ),
                      ),
                    ),
                  ],
                ),
                if (userText.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Javobingiz: $userText',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: isCorrect ? AtgColors.green : AtgColors.red,
                      )),
                ],
                if (!isCorrect && correctText.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text('To\'g\'ri javob: $correctText',
                      style: const TextStyle(fontSize: 12.5, color: AtgColors.green)),
                ],
                if ((q['explanation'] as String?)?.isNotEmpty == true) ...[
                  const SizedBox(height: 6),
                  Text('${q['explanation']}',
                      style: const TextStyle(fontSize: 12, color: AtgColors.sub)),
                ],
              ],
            ),
          ),
        );
      }),
    ];
  }

  bool _isCorrect(String type, Map<String, dynamic> q, dynamic answer) {
    if (type == 'match') {
      final pairs = ((q['pairs'] as List?) ?? const []).whereType<Map>();
      if (answer is! Map) {
        return false;
      }
      for (final pair in pairs) {
        final left = '${pair['left'] ?? ''}';
        if ('${answer[left] ?? ''}' != '${pair['right'] ?? ''}') {
          return false;
        }
      }
      return pairs.isNotEmpty;
    }
    if (answer is! String || answer.isEmpty) {
      return false;
    }
    final correct = '${q['correct'] ?? ''}';
    if (type == 'short') {
      return answer.trim().toLowerCase() == correct.trim().toLowerCase();
    }
    return answer == correct;
  }

  String _answerText(String type, dynamic answer) {
    if (type == 'match') {
      if (answer is Map && answer.isNotEmpty) {
        return answer.entries
            .map((e) => '${e.key} → ${e.value}')
            .join(', ');
      }
      return '';
    }
    return answer is String ? answer : '';
  }

  String _correctText(String type, Map<String, dynamic> q) {
    if (type == 'match') {
      return ((q['pairs'] as List?) ?? const [])
          .whereType<Map>()
          .map((p) => '${p['left']} → ${p['right']}')
          .join(', ');
    }
    return '${q['correct'] ?? ''}';
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.letter,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? letter;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected
          ? AtgColors.primary.withValues(alpha: 0.08)
          : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected ? AtgColors.primary : Theme.of(context).dividerColor,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              if (letter != null) ...[
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AtgColors.primary
                        : AtgColors.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    letter!,
                    style: TextStyle(
                      color: selected ? Colors.white : AtgColors.primary,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (selected)
                const Icon(Icons.check_circle, color: AtgColors.primary, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultStat extends StatelessWidget {
  const _ResultStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AtgColors.sub)),
        ],
      ),
    );
  }
}
