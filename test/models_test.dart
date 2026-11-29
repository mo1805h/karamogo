import 'package:flutter_test/flutter_test.dart';
import 'package:karamogo/models.dart';

void main() {
  test('stars follow the same thresholds as the database', () {
    expect(starsForScore(100), 3);
    expect(starsForScore(90), 3);
    expect(starsForScore(80), 2);
    expect(starsForScore(40), 1);
    expect(starsForScore(20), 0);
  });

  test('a lesson survives the local cache round trip', () {
    final lesson = Lesson.fromJson({
      'id': 'l1',
      'subject': 'calcul',
      'level': 1,
      'sort_order': 1,
      'title_fr': 'Compter',
      'intro_fr': 'On compte.',
      'emoji': '🥭',
      'exercises': [
        {
          'id': 'e2', 'lesson_id': 'l1', 'sort_order': 2, 'kind': 'count_objects',
          'prompt_fr': 'Combien ?', 'display': '🥭🥭', 'options': ['1', '2'], 'answer': '2',
        },
        {
          'id': 'e1', 'lesson_id': 'l1', 'sort_order': 1, 'kind': 'choose_number',
          'prompt_fr': 'Touche 3', 'options': [3, 4], 'answer': 3,
        },
      ],
    });
    final copy = Lesson.fromJson(lesson.toJson());
    expect(copy.exercises.first.id, 'e1'); // sorted by sort_order
    expect(copy.exercises.first.options, ['3', '4']); // numbers become text
    expect(copy.exercises.first.answer, '3');
  });
}
