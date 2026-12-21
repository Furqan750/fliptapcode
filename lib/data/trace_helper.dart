import '../models/trace_step.dart';

/// Builds a [TraceStep] from a short text, so lesson data stays easy to read.
/// [vars] holds the variables AFTER the step, separated by ";", for example
/// "a=[6, 2, 9]; i=1". The value is everything after the first "=" of each
/// part, so a value may contain commas.
TraceStep traceStep(int line, String note, String vars) {
  final variables = <String, String>{};
  for (final part in vars.split(';')) {
    final equals = part.indexOf('=');
    if (equals < 0) continue;
    final name = part.substring(0, equals).trim();
    variables[name] = part.substring(equals + 1).trim();
  }
  return TraceStep(line: line, note: note, variables: variables);
}
