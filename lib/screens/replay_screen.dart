import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';

/// Screen 6. Placeholder: the step-by-step replay comes in Stage 6.
class ReplayScreen extends StatelessWidget {
  const ReplayScreen({super.key, required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Replay: ${drill.title}')),
      body: const Center(
        child: Text('Replay (placeholder)', style: TextStyle(fontSize: 22)),
      ),
    );
  }
}
