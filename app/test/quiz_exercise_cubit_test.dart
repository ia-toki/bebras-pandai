import 'dart:async';

import 'package:bebras_pandai/features/quiz_exercise/presentation/bloc/quiz_exercise_cubit.dart';
import 'package:bebras_pandai/features/quiz_exercise/presentation/model/quiz_exercise_attempt.dart';
import 'package:bebras_pandai/features/quiz_exercise/presentation/repositories/quiz_exercise.dart';
import 'package:flutter_test/flutter_test.dart';

class _PendingWriteRepository extends Fake implements QuizExerciseRepository {
  final writes = <Map<String, Object?>>[];
  final pendingWrites = <Completer<void>>[];

  @override
  Future<void> insertQuizExerciseAttempt(
    String quizParticipantId,
    QuizExerciseAttempt attempt,
  ) {
    writes.add(attempt.toJson());
    final pendingWrite = Completer<void>();
    pendingWrites.add(pendingWrite);
    return pendingWrite.future;
  }
}

void main() {
  late _PendingWriteRepository repository;
  late QuizExerciseCubit cubit;

  setUp(() {
    repository = _PendingWriteRepository();
    cubit = QuizExerciseCubit()
      ..quizParticipantId = 'participant'
      ..quizExerciseRepository = repository
      ..attempt = QuizExerciseAttempt(
        startAt: DateTime(2026),
        totalBlank: 0,
        totalCorrect: 1,
        totalIncorrect: 0,
      );
    addTearDown(cubit.close);
  });

  test('repeated Finish taps save the attempt once', () async {
    final firstFinish = cubit.finishExercise();
    final secondFinish = cubit.finishExercise();

    expect(repository.writes, hasLength(1));
    expect(cubit.state, isA<QuizExerciseFinalization>());

    repository.pendingWrites.single.complete();
    await Future.wait([firstFinish, secondFinish]);
    await cubit.pause();
    await cubit.finishExercise();

    expect(repository.writes, hasLength(1));
    expect(cubit.state, const QuizExerciseFinished('participant'));
  });

  test('timeout uses the same save as a pending manual finish', () async {
    final manualFinish = cubit.finishExercise();
    final timeout = cubit.finishExerciseTimeUp();

    expect(repository.writes, hasLength(1));

    repository.pendingWrites.single.complete();
    await Future.wait([manualFinish, timeout]);

    expect(cubit.state, const QuizExerciseFinished('participant'));
  });

  test('retry after a failed save reuses the original attempt data', () async {
    final firstFinish = cubit.finishExercise();
    repository.pendingWrites.single.completeError(StateError('Save failed'));
    await firstFinish;

    expect(cubit.state, isA<QuizExerciseFailed>());

    final retry = cubit.finishExercise();
    expect(repository.writes, hasLength(2));
    expect(repository.writes.last, repository.writes.first);

    repository.pendingWrites.last.complete();
    await retry;

    expect(cubit.state, const QuizExerciseFinished('participant'));
  });
}
