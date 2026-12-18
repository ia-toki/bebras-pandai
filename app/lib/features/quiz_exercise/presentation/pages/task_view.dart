import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/bases/widgets/atoms/html_cached_image.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/theme/base_colors.dart';
import '../model/quiz_exercise.dart';
import '../model/quiz_exercise_attempt.dart';
import 'task_dialog.dart';

/// Content zoom for the question page. Kept across questions in a session.
final contentScale = ValueNotifier<double>(1);
const _scales = [1.0, 1.25, 1.5, 2.0];

/// Full-page view of one quiz question. The answer choices open from the
/// floating button through [onTaskTap].
class TaskView extends StatelessWidget {
  final Duration? remainingDuration;
  final QuizExercise task;
  final QuizExerciseAttempt attempt;
  final VoidCallback onTaskTap;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onFinish;
  final int currentProblemIndex;
  final int totalProblem;

  /// The saved answer for this question, or null if it has not been answered.
  final String? savedAnswer;

  const TaskView({
    required this.task,
    required this.onTaskTap,
    required this.onFinish,
    required this.attempt,
    required this.currentProblemIndex,
    required this.totalProblem,
    super.key,
    this.onPrevious,
    this.onNext,
    this.savedAnswer,
    this.remainingDuration,
  });

  Future<void> _confirmExit(BuildContext context) async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari latihan?'),
        content: const Text(
          'Latihan akan dianggap selesai dengan jawaban yang sudah disimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Lanjutkan'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: BaseColors.red),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (leave ?? false) onFinish();
  }

  @override
  Widget build(BuildContext context) {
    final label = optionLabel(task, savedAnswer);
    final html = '${task.description.content}${task.question.content}'
        .replaceAll(Assets.sourceImg, Assets.urlImg);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.close),
            onPressed: () => _confirmExit(context),
          ),
          toolbarHeight: 48,
          titleSpacing: 0,
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: Image.asset(
                  '${Assets.flagDir}${task.country}.png',
                  width: 20,
                  height: 14,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Soal ${currentProblemIndex + 1}/$totalProblem'
                      ' · ${task.id}',
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ValueListenableBuilder<double>(
              valueListenable: contentScale,
              builder: (context, scale, _) => IconButton(
                tooltip: 'Ukuran teks ${(scale * 100).round()}%',
                icon: const Icon(Icons.format_size),
                onPressed: () => contentScale.value =
                    _scales[(_scales.indexOf(scale) + 1) % _scales.length],
              ),
            ),
            if (remainingDuration != null)
              Center(child: _TimerChip(remaining: remainingDuration!)),
            const SizedBox(width: 12),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (currentProblemIndex + 1) / totalProblem,
              minHeight: 4,
              backgroundColor: Colors.white24,
              color: Colors.white,
            ),
          ),
        ),
        body: ValueListenableBuilder<double>(
          valueListenable: contentScale,
          builder: (context, scale, _) => LayoutBuilder(
            builder: (context, constraints) {
              final width = min<double>(constraints.maxWidth, 880) * scale;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: max(width, constraints.maxWidth),
                  height: constraints.maxHeight,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: width,
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(scale),
                        ),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 120),
                          children: [
                            HtmlWithCachedImages(
                              data: html,
                              fontSize: 18,
                              scrollWideFigures: task.display.scrollWideFigures,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: onTaskTap,
          icon: Icon(
            label == null ? Icons.touch_app_outlined : Icons.check_circle,
          ),
          label: Text(label == null ? 'Pilih jawaban' : 'Jawaban: $label'),
        ),
        bottomNavigationBar: BottomAppBar(
          height: 64,
          shape: const CircularNotchedRectangle(),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              IconButton(
                tooltip: 'Soal sebelumnya',
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left),
              ),
              const Spacer(),
              if (attempt.totalBlank == 0)
                TextButton(onPressed: onFinish, child: const Text('Selesai')),
              IconButton(
                tooltip: 'Soal berikutnya',
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final low = remaining.inSeconds < 60;
    final text = '${remaining.inMinutes.toString().padLeft(2, '0')}:'
        '${remaining.inSeconds.remainder(60).toString().padLeft(2, '0')}';
    return Semantics(
      label: 'Sisa waktu $text',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: low ? BaseColors.red : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 16,
              color: low ? Colors.white : BaseColors.brightBlue,
            ),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: low ? Colors.white : BaseColors.brightBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
