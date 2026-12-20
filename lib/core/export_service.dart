import 'dart:convert';

import '../models/models.dart';
import 'app_state.dart';
import 'downloads.dart';

/// Testni PDF/DOCX (server) yoki TXT (mahalliy) sifatida saqlaydi.
/// Qaytaradi: saqlangan faylning to'liq yo'li.
Future<String> exportTestFile(TestItem test, String format) async {
  if (format == 'txt') {
    final full = await appState.fetchTest(test.id);
    final source = full.questions.isEmpty ? test : full;
    return saveBytes(
      utf8.encode(buildTestTxt(source)),
      '${safeFileName(test.name)}.txt',
    );
  }
  final file = await appState.exportTest(test.id, format);
  return saveBytes(
    file.bytes,
    file.filename ?? '${safeFileName(test.name)}.$format',
  );
}
