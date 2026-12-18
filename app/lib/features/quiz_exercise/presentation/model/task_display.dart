/// Per-task display settings from the task JSON's optional "display" object.
/// Missing keys, or a missing object, use the defaults.
class TaskDisplay {
  /// "list" (default) or "grid": short choices in two columns.
  final String choiceLayout;

  /// "fit" (default): figures shrink to the screen width. "scroll": wide
  /// figures keep their natural size and scroll sideways so text stays legible.
  final String wideFigures;

  const TaskDisplay({this.choiceLayout = 'list', this.wideFigures = 'fit'});

  factory TaskDisplay.fromJson(Object? json) {
    if (json is! Map) return const TaskDisplay();
    return TaskDisplay(
      choiceLayout: json['choice_layout'] as String? ?? 'list',
      wideFigures: json['wide_figures'] as String? ?? 'fit',
    );
  }

  bool get gridChoices => choiceLayout == 'grid';
  bool get scrollWideFigures => wideFigures == 'scroll';
}
