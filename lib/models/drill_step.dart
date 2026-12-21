/// One question inside a drill. The same class serves all four drill types;
/// each type only uses the fields it needs.
class DrillStep {
  const DrillStep({
    required this.instruction,
    required this.explanation,
    required this.skill,
    this.codeLines,
    this.array = const [],
    this.pointers = const {},
    this.variables = const {},
    this.options = const [],
    this.correctIndex = 0,
    this.correctOrder = const [],
  });

  /// What the student must do, e.g. "Will the loop stop?".
  final String instruction;

  /// Shown after answering, to say why the answer is right or wrong.
  final String explanation;

  /// Skill tag used for the "weakest skills" list, e.g. "Loop condition".
  final String skill;

  /// Code just for this step. If null, the drill's own codeLines are used.
  final List<String>? codeLines;

  /// Visible state: the array values drawn on screen (drag drills use it
  /// as the cells to drop onto).
  final List<String> array;

  /// Visible state: pointer name -> index in [array], e.g. {'i': 0}.
  final Map<String, int> pointers;

  /// Visible state: variable name -> current value, e.g. {'sum': '6'}.
  final Map<String, String> variables;

  /// The choices. Flip: the two faces ("True"/"False"). Order: the logic
  /// steps in shuffled order. Drag and bug: unused.
  final List<String> options;

  /// Correct answer for flip (index in [options]), drag (index in [array])
  /// and bug (0-based index of the code line).
  final int correctIndex;

  /// Correct answer for order drills: indexes into [options], in the
  /// order they should end up.
  final List<int> correctOrder;
}
