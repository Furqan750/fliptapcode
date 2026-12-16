import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';
import 'replay_screen.dart';

/// Screen 5. Placeholder: no real score yet.
class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Result')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            const Text(
              'Result (placeholder)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ReplayScreen(drill: drill)),
                );
              },
              child: const Text('Replay'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              // go back to the first screen on the stack, which is Home
              onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
              child: const Text('Home'),
            ),
          ],
        ),
      ),
    );
  }
}
