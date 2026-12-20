import 'dart:convert';

/// Server ba'zi maydonlarni JSON matn sifatida (yoki ikki marta
/// kodlangan holda) qaytaradi. Shuning uchun avval matnni ochamiz.
dynamic decodeJsonValue(dynamic raw) {
  var value = raw;
  for (var i = 0; i < 3; i++) {
    if (value is! String) {
      return value;
    }
    final text = value.trim();
    if (text.isEmpty) {
      return null;
    }
    try {
      value = jsonDecode(text);
    } catch (_) {
      return null;
    }
  }
  return value;
}

/// Javobni har qanday shaklda Map ga aylantiradi.
Map<String, dynamic>? asJsonMap(dynamic raw) {
  final value = decodeJsonValue(raw);
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return null;
}

/// Matnlar ro'yxatini har qanday shaklda oladi.
List<String>? asJsonStringList(dynamic raw) {
  final value = decodeJsonValue(raw);
  if (value is List) {
    return value.map((e) => '$e').toList();
  }
  return null;
}

/// ATG serveridan keladigan ma'lumot modellari.
class User {
  User({
    required this.id,
    required this.name,
    this.email,
    this.phone,
    this.plan = 'free',
    this.planLabel = 'Bepul reja',
    this.credits = 0,
    this.avatarUrl,
    this.notifEmail = true,
    this.notifTest = true,
    this.notifNews = false,
  });

  final int id;
  final String name;
  final String? email;
  final String? phone;
  final String plan;
  final String planLabel;
  final int credits;
  final String? avatarUrl;
  final bool notifEmail;
  final bool notifTest;
  final bool notifNews;

  bool get isPremium => const ['pro', 'ultra', 'teacher_ultra', 'student_ultra'].contains(plan);
  bool get isTeacher => const ['teacher', 'teacher_ultra'].contains(plan);

  static const _planLabels = {
    'free': 'Bepul reja',
    'student': 'O\'quvchi rejasi',
    'teacher': 'O\'qituvchi rejasi',
  };

  factory User.fromJson(Map<String, dynamic> json) {
    final plan = (json['plan'] as String?) ?? 'free';
    return User(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? 'Foydalanuvchi',
        email: json['email'] as String?,
        phone: json['phone'] as String?,
        plan: plan,
        planLabel: (json['plan_label'] as String?) ??
            _planLabels[plan] ??
            'Bepul reja',
        credits: (json['credits'] as num?)?.toInt() ?? 0,
        avatarUrl: json['avatar_url'] as String?,
        notifEmail: json['notif_email'] == true,
        notifTest: json['notif_test'] == true,
        notifNews: json['notif_news'] == true,
      );
  }
}

class TestItem {
  TestItem({
    required this.id,
    required this.name,
    required this.subject,
    this.difficulty = 'orta',
    this.questionCount = 0,
    this.score = 0,
    this.answeredQuestions = 0,
    this.correctAnswers = 0,
    this.aiGenerated = false,
    this.takenAt,
    this.createdAt,
    this.answersOpen = false,
    this.answersReleaseAt,
    this.questions = const [],
    this.userAnswers,
    this.image,
    this.images,
    this.questionTypes = const {},
  });

  final int id;
  final String name;
  final String subject;
  final String difficulty;
  final int questionCount;
  final int score;
  final int answeredQuestions;
  final int correctAnswers;
  final bool aiGenerated;
  final int? takenAt;
  final int? createdAt;
  final bool answersOpen;
  final int? answersReleaseAt;
  final List<Map<String, dynamic>> questions;
  final Map<String, dynamic>? userAnswers;
  final String? image;
  final List<String>? images;

  /// Qaysi savol turlari tanlangani: `mc`, `tf`, `short`, `match`.
  final Map<String, bool> questionTypes;

  /// `GET /api/tests/{id}` `takenAt` qaytarmaydi, shuning uchun
  /// javoblar ochilish vaqti yoki ball orqali aniqlaymiz.
  bool get isDone =>
      takenAt != null ||
      answersReleaseAt != null ||
      score > 0 ||
      (userAnswers != null && userAnswers!.isNotEmpty);

  factory TestItem.fromJson(Map<String, dynamic> json) => TestItem(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? 'Test',
        subject: (json['subject'] as String?) ?? 'Umumiy',
        difficulty: (json['difficulty'] as String?) ?? 'orta',
        questionCount: (json['questionCount'] as num?)?.toInt() ??
            (json['question_count'] as num?)?.toInt() ??
            0,
        score: (json['score'] as num?)?.toInt() ?? 0,
        answeredQuestions: (json['answeredQuestions'] as num?)?.toInt() ?? 0,
        correctAnswers: (json['correctAnswers'] as num?)?.toInt() ?? 0,
        aiGenerated: json['aiGenerated'] == true,
        takenAt: (json['takenAt'] as num?)?.toInt(),
        createdAt: (json['createdAt'] as num?)?.toInt(),
        answersOpen: json['answersOpen'] == true,
        answersReleaseAt: (json['answersReleaseAt'] as num?)?.toInt(),
        questions: (decodeJsonValue(json['questions']) is List
                ? (decodeJsonValue(json['questions']) as List)
                : const [])
            .whereType<Map>()
            .map((q) => Map<String, dynamic>.from(q))
            .toList(),
        userAnswers: answersFrom(json['userAnswers']),
        image: json['image'] as String?,
        images: asJsonStringList(json['images']),
        questionTypes: (asJsonMap(json['questionTypes']) ?? const {})
            .map((k, v) => MapEntry(k, v == true)),
      );
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.title,
    this.message = '',
    this.read = false,
    this.time,
  });

  final int id;
  final String title;
  final String message;
  final bool read;
  final int? time;

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: (json['id'] as num?)?.toInt() ?? 0,
        title: (json['title'] as String?) ?? '',
        message: (json['message'] as String?) ?? '',
        read: json['read'] == true,
        time: (json['time'] as num?)?.toInt(),
      );
}

class LeaderEntry {
  LeaderEntry({
    required this.rank,
    required this.name,
    this.userId = 0,
    this.plan = 'free',
    this.testsTaken = 0,
    this.avgScore = 0,
    this.isMe = false,
  });

  final int rank;
  final int userId;
  final String name;
  final String plan;
  final int testsTaken;
  final int avgScore;
  final bool isMe;

  factory LeaderEntry.fromJson(Map<String, dynamic> json) => LeaderEntry(
        rank: (json['rank'] as num?)?.toInt() ?? 0,
        userId: (json['userId'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? 'Foydalanuvchi',
        plan: (json['plan'] as String?) ?? 'free',
        testsTaken: (json['testsTaken'] as num?)?.toInt() ?? 0,
        avgScore: (json['avgScore'] as num?)?.toInt() ?? 0,
        isMe: json['isMe'] == true,
      );
}

class SchoolClass {
  SchoolClass({
    required this.id,
    required this.name,
    this.teacherName,
    this.members = 0,
  });

  final int id;
  final String name;
  final String? teacherName;
  final int members;

  factory SchoolClass.fromJson(Map<String, dynamic> json) => SchoolClass(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? 'Sinf',
        teacherName: json['teacherName'] as String?,
        members: (json['members'] as num?)?.toInt() ?? 0,
      );
}

class Assignment {
  Assignment({
    required this.id,
    required this.name,
    this.subject,
    this.questionCount = 0,
    this.done = false,
    this.runTestId,
    this.score,
    this.assignedAt,
  });

  final int id;
  final String name;
  final String? subject;
  final int questionCount;
  final bool done;
  final int? runTestId;
  final int? score;
  final int? assignedAt;

  factory Assignment.fromJson(Map<String, dynamic> json) => Assignment(
        id: (json['assignmentId'] as num?)?.toInt() ?? 0,
        name: (json['name'] as String?) ?? 'Sinf testi',
        subject: json['subject'] as String?,
        questionCount: (json['questionCount'] as num?)?.toInt() ?? 0,
        done: json['done'] == true,
        runTestId: (json['runTestId'] as num?)?.toInt(),
        score: (json['score'] as num?)?.toInt(),
        assignedAt: (json['assignedAt'] as num?)?.toInt(),
      );
}

class ChatMessage {
  ChatMessage({
    required this.id,
    required this.message,
    required this.sender,
    this.mine = false,
    this.role = 'student',
    this.time,
  });

  final int id;
  final String sender;
  final String message;
  final bool mine;
  final String role;
  final int? time;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => ChatMessage(
        id: (json['id'] as num?)?.toInt() ?? 0,
        sender: (json['sender'] as String?) ?? 'Foydalanuvchi',
        message: (json['message'] as String?) ?? '',
        mine: json['mine'] == true,
        role: (json['role'] as String?) ?? 'student',
        time: (json['time'] as num?)?.toInt(),
      );
}

/// Tayyor savol (web frontend bilan bir xil shakl).
class Question {
  Question({
    required this.type,
    required this.text,
    this.options = const [],
    this.correct,
    this.explanation,
    this.pairs = const [],
  });

  final String type; // mc | tf | short | match
  final String text;
  final List<String> options;
  final String? correct;
  final String? explanation;
  final List<Map<String, String>> pairs;

  factory Question.fromJson(Map<String, dynamic> json) => Question(
        type: (json['type'] as String?) ?? 'mc',
        text: (json['q'] as String?) ?? (json['question'] as String?) ?? '',
        options: (json['options'] as List?)?.map((o) => '$o').toList() ??
            const [],
        correct: json['correct'] == null ? null : '${json['correct']}',
        explanation: json['explanation'] as String?,
        pairs: ((json['pairs'] as List?) ?? const [])
            .whereType<Map>()
            .map((p) => {
                  'left': '${p['left'] ?? ''}',
                  'right': '${p['right'] ?? ''}',
                })
            .toList(),
      );
}

/// PHP assotsiativ massivni JSON ga `{...}` yoki `[...]` ko'rinishida beradi.
Map<String, dynamic>? answersFrom(dynamic raw) {
  final value = decodeJsonValue(raw);
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  if (value is List) {
    return {
      for (var i = 0; i < value.length; i++) '$i': value[i],
    };
  }
  return null;
}

String formatDate(int? millis) {
  if (millis == null) {
    return '';
  }
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  const months = [
    'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun',
    'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

String formatTime(int? millis) {
  if (millis == null) {
    return '';
  }
  final d = DateTime.fromMillisecondsSinceEpoch(millis);
  return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')} '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
