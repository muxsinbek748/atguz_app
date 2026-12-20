import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/models.dart';

/// Faylni yuklamalar papkasiga saqlaydi va to'liq yo'lini qaytaradi.
Future<String> saveBytes(List<int> bytes, String filename) async {
  Directory dir;
  if (Platform.isAndroid || Platform.isIOS) {
    dir = await getApplicationDocumentsDirectory();
  } else {
    dir = await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
  }
  final safe = filename.replaceAll(RegExp(r'[^a-zA-Z0-9_. -]'), '_');
  final file = File('${dir.path}/$safe');
  await file.writeAsBytes(bytes);
  return file.path;
}

String safeFileName(String name) {
  final clean = name.replaceAll(RegExp(r'[^a-zA-Z0-9_ -]'), '_').trim();
  return (clean.isEmpty ? 'test' : clean).substring(
    0,
    clean.length > 50 ? 50 : clean.length,
  );
}

/// Web `downloadTest` bilan bir xil matnli (TXT) ko'rinish.
String buildTestTxt(TestItem test) {
  final lines = <String>[];
  lines.add('=' * 60);
  lines.add('  ATG — AI Test Generator');
  lines.add('=' * 60);
  lines.add('');
  lines.add('Test nomi:      ${test.name}');
  lines.add('Fan:            ${test.subject}');
  lines.add('Qiyinchilik:    ${test.difficulty}');
  lines.add('Savollar soni:  ${test.questionCount}');
  lines.add('Ball:           ${test.score}%');
  lines.add('Sana:           ${formatDate(test.createdAt)}');
  lines.add('AI:             ${test.aiGenerated ? 'Ha' : 'Yo\'q'}');
  lines.add('');
  lines.add('-' * 60);
  lines.add('');

  for (var i = 0; i < test.questions.length; i++) {
    final q = Question.fromJson(test.questions[i]);
    lines.add('${i + 1}. ${q.text}');
    lines.add('');
    if (q.type == 'mc') {
      for (var j = 0; j < q.options.length; j++) {
        final letter = String.fromCharCode(65 + j);
        final opt = q.options[j].replaceFirst(RegExp(r'^[A-Da-d]\)\s*'), '');
        lines.add('   $letter) $opt');
      }
    } else if (q.type == 'tf') {
      lines.add('   A) To\'g\'ri    B) Noto\'g\'ri');
    } else if (q.type == 'short') {
      lines.add('   Javob: ____________________');
    } else if (q.type == 'match' && q.pairs.isNotEmpty) {
      for (final p in q.pairs) {
        lines.add('   ${p['left']} — ${p['right']}');
      }
    }
    if (q.correct != null) {
      lines.add('');
      lines.add('   To\'g\'ri javob: ${q.correct}');
    }
    lines.add('');
  }
  return lines.join('\n');
}
