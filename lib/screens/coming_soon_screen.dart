import 'package:material_ui/material_ui.dart';

import '../models/drill.dart';

/// Shown for drill types that are not built yet (drag, order, bug).
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.drill});

  final Drill drill;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(drill.title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, size: 80),
              const SizedBox(height: 16),
              Text(
                'The ${drill.type.label} drill is coming soon!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Try the Loops topic for now.'),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
