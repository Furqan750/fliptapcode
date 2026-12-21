import 'package:material_ui/material_ui.dart';

import '../data/app_topics.dart';
import '../models/attempt_record.dart';
import '../models/topic.dart';
import '../services/attempt_store.dart';
import '../services/progress_stats.dart';
import '../widgets/app_logo.dart';
import '../widgets/stats_row.dart';
import '../widgets/topic_card.dart';
import 'drill_screen.dart';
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

  // Numbers calculated from the saved attempts. Empty until loaded.
  ProgressStats _stats = ProgressStats.fromAttempts(const [], DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  /// Loads the attempts. A storage problem gives an empty list, never a crash.
  Future<List<AttemptRecord>> _loadAttempts() async {
    try {
      return await attemptStore.loadAttempts();
    } catch (_) {
      return [];
    }
  }

  Future<void> _loadStats() async {
    final attempts = await _loadAttempts();
    if (!mounted) return;
    setState(() {
      _stats = ProgressStats.fromAttempts(attempts, DateTime.now());
    });
  }

  /// Opens [page], and refreshes the numbers when we come back.
  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    await _loadStats();
  }

  Future<void> _practiceWeakTopic() async {
    final attempts = await _loadAttempts();
    if (!mounted) return;
    final stats = ProgressStats.fromAttempts(attempts, DateTime.now());
    final messenger = ScaffoldMessenger.of(context);

    final topicId = stats.weakestTopicId([for (final t in appTopics) t.id]);
    if (topicId == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Finish a drill first, then I can find your weak topic.',
          ),
        ),
      );
      return;
    }

    final topic = appTopics.firstWhere((t) => t.id == topicId);
    var drill = stats.weakestDrill(topic);
    if (drill == null) return;
    // Be safe: a locked drill cannot be opened, so use the first drill.
    if (!stats.isUnlocked(topic, topic.drills.indexOf(drill))) {
      drill = topic.drills.first;
    }
    final percent = ((stats.accuracyOfTopic(topicId) ?? 0) * 100).round();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Weakest topic: ${topic.title} ($percent% accuracy)'),
        duration: const Duration(seconds: 2),
      ),
    );
    await _open(DrillScreen(drill: drill, topic: topic));
  }

  String _accuracyText(Topic topic) {
    final accuracy = _stats.accuracyOfTopic(topic.id);
    if (accuracy == null) return 'Not started yet';
    final passed = _stats.passedCount(topic);
    return 'Accuracy: ${(accuracy * 100).round()}% · '
        '$passed/${topic.drills.length} drills passed';
  }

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
        onDestinationSelected: (index) {
          setState(() => _tabIndex = index);
          if (index == 0) _loadStats(); // e.g. after a reset in Settings
        },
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
        // small header with the logo
        const Row(
          children: [
            AppLogo(size: 40),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'Flip Tap Code',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          'Pick a topic',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        StatsRow(streakDays: _stats.streakDays, xp: _stats.totalXp),
        const SizedBox(height: 16),
        for (final topic in appTopics) ...[
          TopicCard(
            topic: topic,
            accuracyText: _accuracyText(topic),
            onTap: () => _open(TopicPathScreen(topic: topic)),
          ),
          const SizedBox(height: 12),
        ],
        OutlinedButton(
          onPressed: _practiceWeakTopic,
          child: const Text('Practice weak topic'),
        ),
      ],
    );
  }
}
