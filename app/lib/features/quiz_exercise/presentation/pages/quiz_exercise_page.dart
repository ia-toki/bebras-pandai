// ignore_for_file: lines_longer_than_80_chars, require_trailing_commas, inference_failure_on_function_invocation

part of '_pages.dart';

class QuizExercisePage extends StatefulWidget {
  final String? quizParticipantId;
  const QuizExercisePage({super.key, this.quizParticipantId});

  @override
  State<QuizExercisePage> createState() => _QuizExercisePageState();
}

class _QuizExercisePageState extends State<QuizExercisePage> {
  late final QuizExerciseCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<QuizExerciseCubit>();
    if (_cubit.quizParticipantId == widget.quizParticipantId &&
        _cubit.state is QuizExercisePaused) {
      _cubit.resume();
    } else {
      _cubit.initialize(quizParticipantId: widget.quizParticipantId);
    }
  }

  @override
  void dispose() {
    _cubit.pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<QuizExerciseCubit, QuizExerciseState>(
      listenWhen: (context, state) => state is QuizExerciseFinished,
      listener: (context, state) {
        if (state is QuizExerciseFinished) {
          context.pushReplacement(
            Uri(
              path: '/quiz_result',
              queryParameters: {
                'quiz_participant_id': state.quizParticipantId,
              },
            ).toString(),
          );
          context.read<QuizStartCubit>().initialize(widget.quizParticipantId);
          context.read<QuizRegistrationCubit>().fetchParticipantWeeklyQuiz();
        }
      },
      buildWhen: (context, state) => state is! QuizExerciseFinished,
      builder: (context, state) {
        if (state is QuizExerciseShow) {
          final cubit = context.read<QuizExerciseCubit>();
          return TaskView(
            task: state.quizExercise,
            attempt: state.attempt,
            remainingDuration: state.remainingDuration,
            currentProblemIndex: state.currentProblemIndex,
            totalProblem: state.totalProblem,
            savedAnswer:
                state.answer.verdict == null ? null : state.answer.answer,
            onTaskTap: onAnswerTap,
            onFinish: cubit.finishExercise,
            onPrevious:
                state.currentProblemIndex > 0 ? cubit.toPreviousQuestion : null,
            onNext: state.currentProblemIndex < state.totalProblem - 1
                ? cubit.toNextQuestion
                : null,
          );
        }
        return BebrasScaffold(
          body: Center(
            child: state is QuizExerciseFailed
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(state.error, textAlign: TextAlign.center),
                  )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  void onAnswerTap() {
    showChoiceDialog<void>(
      context,
      (context) => BlocBuilder<QuizExerciseCubit, QuizExerciseState>(
        buildWhen: (context, state) => state is QuizExerciseShow,
        builder: (context, state) {
          if (state is QuizExerciseShow) {
            return TaskDialog(
              task: state.quizExercise,
              preview: false,
              answer: state.answer.answer,
              error: state.modalErrorMessage,
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
