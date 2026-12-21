import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Dark box showing the code, plus small chips with the current variables.
/// Either part is left out when it has nothing to show.
class CodePanel extends StatelessWidget {
  const CodePanel({super.key, required this.lines, required this.variables});

  final List<String> lines;
  final Map<String, String> variables;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (lines.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final line in lines)
                  Text(
                    line,
                    style: const TextStyle(
                      fontFamily: codeFontFamily,
                      fontSize: 15,
                      height: 1.5,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        if (variables.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in variables.entries)
                Chip(
                  label: Text(
                    '${entry.key} = ${entry.value}',
                    style: const TextStyle(
                      fontFamily: codeFontFamily,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
