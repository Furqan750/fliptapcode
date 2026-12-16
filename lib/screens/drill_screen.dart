import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import 'result_screen.dart';

/// Screen 4. Placeholder: no timer, hearts or drill widget yet.
/// The button just pretends the drill was finished.
class DrillScreen extends StatelessWidget {
  const DrillScreen({super.key, required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(drill.title)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Type: ${drill.type.label}',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 16),
            Text(drill.steps.first.instruction),
            const Spacer(),
            FilledButton(
              onPressed: () {
                // replace, so Back from Result does not return to the drill
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => ResultScreen(drill: drill)),
                );
              },
              child: const Text('Finish drill'),
            ),
          ],
        ),
      ),
    );
  }
}
