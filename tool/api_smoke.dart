// ignore_for_file: avoid_print
// ATG API bilan haqiqiy oqimni tekshiruvchi skript.
// Ishga tushirish: dart run tool/api_smoke.dart
import 'dart:io';

import 'package:atg_app/core/api_client.dart';
import 'package:atg_app/models/models.dart';

Future<void> main() async {
  final api = ApiClient(baseUrl: 'http://127.0.0.1:8001');
  final email = 'smoke${DateTime.now().millisecondsSinceEpoch}@example.com';

  await api.ping();
  print('ping: ok');

  final reg = await api.post('/api/auth/register', body: {
    'name': 'Smoke Test',
    'email': email,
    'phone': '',
    'password': 'secret123',
  });
  final user = User.fromJson(Map<String, dynamic>.from(reg['user'] as Map));
  print('register: ${user.id} ${user.name} ${user.planLabel} ${user.credits}');
  assert(api.cookies.containsKey('laravel-session'), 'sessiya cookie saqlanmadi');

  final profile = await api.get('/api/user/profile');
  final me = User.fromJson(Map<String, dynamic>.from(profile['user'] as Map));
  print('profile: ${me.email} plan=${me.plan}');

  final testId = await _createTest(api);
  print('create test: id=$testId');

  final list = await api.get('/api/tests');
  final tests = ((list['tests'] as List?) ?? const [])
      .whereType<Map>()
      .map((t) => TestItem.fromJson(Map<String, dynamic>.from(t)))
      .toList();
  final item = tests.firstWhere((t) => t.id == testId);
  print('list: ${tests.length} ta, nom="${item.name}", isDone=${item.isDone}');

  final submit = await api.post('/api/tests/$testId/submit', body: {
    'userAnswers': {
      '0': 'Toshkent',
      '1': 'To\'g\'ri',
    },
  });
  print('submit: score=${submit['score']} correct=${submit['correctCount']} '
      'open=${submit['answersOpen']}');

  final detail = await api.get('/api/tests/$testId');
  final taken = TestItem.fromJson(Map<String, dynamic>.from(detail['test'] as Map));
  print('detail: isDone=${taken.isDone} release=${taken.answersReleaseAt != null} '
      'correctAnswers=${taken.correctAnswers}');

  await api.post('/api/notifications', body: {
    'title': 'Smoke',
    'message': 'Test xabari',
    'icon': 'fa-solid fa-bell',
  });
  final notif = await api.get('/api/notifications');
  final notifications = ((notif['notifications'] as List?) ?? const [])
      .whereType<Map>()
      .map((n) => AppNotification.fromJson(Map<String, dynamic>.from(n)))
      .toList();
  print('notifications: ${notifications.length} ta, birinchi="${notifications.first.title}"');

  final board = await api.get('/api/leaderboard');
  print('leaderboard: rank=${board['myRank']} total=${board['totalUsers']}');

  final credits = await api.get('/api/credits');
  print('credits: ${credits['credits']} blocked=${credits['isBlocked']}');

  await api.delete('/api/tests/$testId');
  print('delete: ok');

  final logout = await api.post('/api/auth/logout');
  print('logout: ${logout['success']}');
  print('\nSMOKE OK — cookie: ${api.cookies.keys.toList()}');
  exit(0);
}

Future<int> _createTest(ApiClient api) async {
  final data = await api.post('/api/tests', body: {
    'name': 'Smoke matematika',
    'subject': 'Matematika',
    'difficulty': 'orta',
    'questionCount': 2,
    'questionTypes': {'mc': true, 'tf': true},
    'text': '',
    'aiGenerated': true,
    'questions': [
      {
        'type': 'mc',
        'q': 'O\'zbekiston poytaxti qaysi shahar?',
        'options': ['Toshkent', 'Samarqand', 'Buxoro', 'Xiva'],
        'correct': 'Toshkent',
        'explanation': 'Toshkent — poytaxt.',
      },
      {
        'type': 'tf',
        'q': '2 + 2 = 4',
        'correct': 'To\'g\'ri',
        'explanation': 'To\'g\'ri.',
      },
    ],
    'images': const [],
  });
  return (data['test_id'] as num).toInt();
}
