import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Dark box with numbered code lines. One line can be highlighted; the
/// highlight slides from line to line when [highlightedLine] changes.
/// Used by the lessons (amber highlight) and the replay (red "BUG" line).
class CodeBox extends StatelessWidget {
  const CodeBox({
    super.key,
    required this.lines,
    this.highlightedLine,
    this.highlightColor = AppColors.accent,
    this.highlightLabel,
  });

  final List<String> lines;

  /// 0-based index of the highlighted line, or null for none.
  final int? highlightedLine;
  final Color highlightColor;

  /// Small label at the end of the highlighted line, e.g. "BUG".
  final String? highlightLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          for (var i = 0; i < lines.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              color: i == highlightedLine
                  ? highlightColor.withValues(alpha: 0.4)
                  : Colors.transparent,
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontFamily: codeFontFamily,
                        color: Colors.white54,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      lines[i],
                      style: const TextStyle(
                        fontFamily: codeFontFamily,
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (i == highlightedLine && highlightLabel != null)
                    Text(
                      highlightLabel!,
                      style: TextStyle(
                        color: highlightColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
