import 'package:material_ui/material_ui.dart';

/// Asks "Quit drill?". Returns true if the student chose Quit.
Future<bool?> showQuitDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Quit drill?'),
      content: const Text('Your progress in this drill will be lost.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Keep going'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Quit'),
        ),
      ],
    ),
  );
}
