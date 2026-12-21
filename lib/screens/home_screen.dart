import 'package:material_ui/material_ui.dart';

import '../data/placeholder_topics.dart';
import '../widgets/topic_card.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';
import 'topic_path_screen.dart';

/// Screen 2. Holds the bottom bar and switches between the three tabs.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    // The Progress and Settings screens have their own Scaffold,
    // so we only swap the body here.
    final pages = [
      _buildHomeTab(),
      const ProgressScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tabIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (index) => setState(() => _tabIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Pick a topic',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Streak and XP will appear here.'),
        const SizedBox(height: 16),
        for (final topic in placeholderTopics) ...[
          TopicCard(
            topic: topic,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TopicPathScreen(topic: topic),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton(
          onPressed: () {}, // wired up in Stage 5
          child: const Text('Practice weak topic'),
        ),
      ],
    );
  }
}
