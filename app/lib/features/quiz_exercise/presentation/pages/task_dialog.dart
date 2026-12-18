import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/bases/widgets/atoms/html_cached_image.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/theme/base_colors.dart';
import '../bloc/quiz_exercise_cubit.dart';
import '../model/quiz_exercise.dart';

/// Opens [builder] as a dialog that grows out of the floating answer button
/// at the bottom of the screen.
Future<T?> showChoiceDialog<T>(BuildContext context, WidgetBuilder builder) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 240),
    pageBuilder: (context, _, __) => builder(context),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: Alignment.bottomCenter,
          scale: Tween<double>(begin: 0.2, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Letter shown before an option, e.g. `A`, for the option with [answerId].
String? optionLabel(QuizExercise task, String? answerId) {
  final index = task.question.options.indexWhere((o) => o.id == answerId);
  return index < 0 ? null : String.fromCharCode(65 + index);
}

class TaskDialog extends StatefulWidget {
  final String? answer;
  final String? error;
  final bool preview;
  final QuizExercise task;
  const TaskDialog({
    required this.task,
    required this.preview,
    super.key,
    this.answer,
    this.error,
  });

  @override
  State<TaskDialog> createState() => _TaskDialogState();
}

class _TaskDialogState extends State<TaskDialog> {
  String? _error;

  QuizExercise get task => widget.task;
  bool get _answered => (widget.answer ?? '').isNotEmpty;

  void _submit() {
    if (!_answered) {
      setState(() {
        _error = task.type == 'SHORT_ANSWER'
            ? 'Isi jawabanmu terlebih dahulu.'
            : 'Pilih salah satu jawaban.';
      });
      return;
    }
    context.read<QuizExerciseCubit>().submitAnswer();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final error = _error ?? widget.error;

    return Dialog(
      insetPadding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.preview ? 'Pilihan jawaban' : 'Pilih jawaban',
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: task.type == 'SHORT_ANSWER'
                    ? TextFormField(
                        initialValue: widget.answer,
                        enabled: !widget.preview,
                        autofocus: !widget.preview,
                        decoration: const InputDecoration(
                          labelText: 'Jawabanmu',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() => _error = null);
                          context.read<QuizExerciseCubit>().fillAnswer(value);
                        },
                        onFieldSubmitted: (_) => _submit(),
                      )
                    : ChoiceOptions(
                        task: task,
                        selected: widget.answer,
                        enabled: !widget.preview,
                        onChanged: (value) {
                          setState(() => _error = null);
                          context.read<QuizExerciseCubit>().selectAnswer(value);
                        },
                      ),
              ),
            ),
            if (error != null && error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  error,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: BaseColors.red),
                ),
              ),
            if (!widget.preview)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: const Text('Simpan jawaban'),
                      ),
                    ),
                  ],
                ),
              )
            else
              const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Answer choices as a radio group: a list, or two columns when the task's
/// display config asks for a grid (short choices such as numbers).
class ChoiceOptions extends StatelessWidget {
  const ChoiceOptions({
    required this.task,
    required this.selected,
    required this.onChanged,
    super.key,
    this.enabled = true,
  });

  final QuizExercise task;
  final String? selected;
  final bool enabled;
  final ValueChanged<String> onChanged;

  Widget _content(String content) {
    if (task.type != 'MULTIPLE_CHOICE_IMAGE') {
      return HtmlWithCachedImages(data: content, fontSize: 17);
    }
    final url = content.replaceAll(Assets.sourceImg, Assets.urlImg);
    return Uri.tryParse(url)?.path.toLowerCase().endsWith('.svg') ?? false
        ? SvgPicture.network(url, height: 72, alignment: Alignment.centerLeft)
        : Image.network(url, height: 72, alignment: Alignment.centerLeft);
  }

  @override
  Widget build(BuildContext context) {
    final tiles = [
      for (final entry in task.question.options.asMap().entries)
        _OptionTile(
          label: String.fromCharCode(65 + entry.key),
          value: entry.value.id,
          selected: entry.value.id == selected,
          enabled: enabled,
          child: _content(entry.value.content),
        ),
    ];
    return RadioGroup<String>(
      groupValue: selected,
      onChanged: (value) {
        if (enabled && value != null) onChanged(value);
      },
      child: Column(
        children: task.display.gridChoices
            ? [
                for (var i = 0; i < tiles.length; i += 2)
                  Row(
                    children: [
                      Expanded(child: tiles[i]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: i + 1 < tiles.length
                            ? tiles[i + 1]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
              ]
            : tiles,
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.value,
    required this.selected,
    required this.enabled,
    required this.child,
  });

  final String label;
  final String value;
  final bool selected;
  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: selected ? const Color(0xFFE3F6FC) : const Color(0xFFF6F8FA),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? BaseColors.brightBlue : Colors.transparent,
            width: 2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: RadioListTile<String>(
          value: value,
          enabled: enabled,
          controlAffinity: ListTileControlAffinity.trailing,
          contentPadding: const EdgeInsets.only(left: 12, right: 4),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                margin: const EdgeInsets.only(top: 4, right: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? BaseColors.brightBlue : Colors.white,
                  border: Border.all(color: BaseColors.brightBlue, width: 2),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : BaseColors.brightBlue,
                  ),
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}
