/// One step of running a piece of code, shown in a lesson.
class TraceStep {
  const TraceStep({
    required this.line,
    required this.note,
    required this.variables,
  });

  /// 0-based index of the code line to highlight during this step.
  final int line;

  /// What happens in this step, in plain English.
  final String note;

  /// Variable values AFTER this step, e.g. {'i': '1', 'sum': '0'}.
  final Map<String, String> variables;
}
