import 'dart:convert';
import 'dart:io';

import 'package:bebras_pandai/features/quiz_exercise/presentation/model/quiz_exercise.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every guest archive task parses and has a valid answer key', () {
    final tasks = (jsonDecode(File('assets/guest/tasks.json').readAsStringSync())
            as List<dynamic>)
        .cast<Map<String, dynamic>>();

    expect(tasks, isNotEmpty);
    for (final json in tasks) {
      final task = QuizExercise.fromJson(json);
      final optionIds = task.question.options.map((o) => o.id).toSet();
      expect(optionIds, isNotEmpty, reason: task.id);
      expect(task.answer.correctAnswer, isNotEmpty, reason: task.id);
      expect(optionIds.containsAll(task.answer.correctAnswer), isTrue,
          reason: task.id);
      expect(Uri.parse(json['source_url'] as String).isAbsolute, isTrue,
          reason: task.id);
      expect(['list', 'grid'], contains(task.display.choiceLayout),
          reason: task.id);
      expect(['fit', 'scroll'], contains(task.display.wideFigures),
          reason: task.id);
    }
  });
}
