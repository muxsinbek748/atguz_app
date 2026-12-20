import 'package:flutter_test/flutter_test.dart';

import 'package:atg_app/models/models.dart';

void main() {
  test('Server `questionTypes` ni matn qilib qaytarsa ham o\'qiladi', () {
    // Bu javob haqiqiy serverdan (atguz.up.railway.app) olingan.
    final json = {
      'id': 5,
      'name': 'Smoke algebra',
      'subject': 'Matematika',
      'difficulty': 'orta',
      'questionCount': 2,
      'questions': [
        {
          'type': 'mc',
          'q': '2+2?',
          'options': ['3', '4', '5', '6'],
        },
      ],
      'score': 0,
      'aiGenerated': true,
      'image': null,
      'images': null,
      'answersReleaseAt': null,
      'answersOpen': false,
      'userAnswers': null,
      'createdAt': 1797781417000,
      'questionTypes': '{"mc":true,"tf":true}',
      'text': '1. 2+2?',
      'answeredQuestions': 0,
      'correctAnswers': 0,
      'takenAt': null,
    };

    final test = TestItem.fromJson(Map<String, dynamic>.from(json));

    expect(test.name, 'Smoke algebra');
    expect(test.questionCount, 2);
    expect(test.questions, hasLength(1));
    expect(test.questionTypes['mc'], isTrue);
    expect(test.questionTypes['tf'], isTrue);
    expect(test.questionTypes.containsKey('short'), isFalse);
    expect(test.createdAt, 1797781417000);
  });

  test('Ikki marta kodlangan JSON ham o\'qiladi', () {
    final test = TestItem.fromJson({
      'id': 1,
      'name': 'Test',
      'subject': 'Umumiy',
      'questionTypes': '"{\\"mc\\":true}"',
      'userAnswers': '{"0":"A"}',
      'images': '["data:image/png;base64,AAA"]',
    });

    expect(test.questionTypes['mc'], isTrue);
    expect(test.userAnswers?['0'], 'A');
    expect(test.images, hasLength(1));
  });
}
