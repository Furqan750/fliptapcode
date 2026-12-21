import 'package:material_ui/material_ui.dart';

import '../models/attempt_record.dart';
import '../models/topic.dart';
import '../services/attempt_store.dart';
import '../services/progress_stats.dart';
import '../theme/app_colors.dart';
import 'drill_screen.dart';
import 'lesson_screen.dart';

/// How a drill circle looks on the path.
enum NodeState { passed, open, locked, soon }

/// Screen 3. Shows the lesson and the four drills of a topic as a vertical
/// path. Drill 1 is open; the next drill opens when the one before it was
/// passed once.
class TopicPathScreen extends StatefulWidget {
  const TopicPathScreen({super.key, required this.topic});

  final Topic topic;

  @override
  State<TopicPathScreen> createState() => _TopicPathScreenState();
}

class _TopicPathScreenState extends State<TopicPathScreen> {
  ProgressStats _stats = ProgressStats.fromAttempts(const [], DateTime.now());

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    List<AttemptRecord> attempts;
    try {
      attempts = await attemptStore.loadAttempts();
    } catch (_) {
      attempts = [];
    }
    if (!mounted) return;
    setState(() {
      _stats = ProgressStats.fromAttempts(attempts, DateTime.now());
    });
  }

  /// Opens [page] and refreshes the path when we come back.
  Future<void> _open(Widget page) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    await _loadStats();
  }

  NodeState _stateOf(int index) {
    final drill = widget.topic.drills[index];
    if (drill.comingSoon) return NodeState.soon;
    if (_stats.passedDrillIds.contains(drill.id)) return NodeState.passed;
    if (_stats.isUnlocked(widget.topic, index)) return NodeState.open;
    return NodeState.locked;
  }

  void _tapDrill(int index) {
    final topic = widget.topic;
    final drill = topic.drills[index];
    switch (_stateOf(index)) {
      case NodeState.locked:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Pass '${topic.drills[index - 1].title}' first."),
          ),
        );
      case NodeState.soon:
        _open(DrillScreen(drill: drill, topic: topic)); // Coming soon page
      case NodeState.passed || NodeState.open:
        _open(DrillScreen(drill: drill, topic: topic));
    }
  }

  /// Big topic icon (it arrives from the Home card with a Hero) and the
  /// topic description.
  Widget _buildHeader(Topic topic) {
    return Row(
      children: [
        Hero(
          tag: 'topic-${topic.id}',
          child: const Material(
            color: Colors.transparent,
            child: CircleAvatar(
              radius: 32,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.code, size: 32, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(topic.description, style: const TextStyle(fontSize: 18)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.topic;
    final lesson = topic.lesson;

    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildHeader(topic),
          const SizedBox(height: 16),
          // The Learn node comes first and is never locked.
          _PathNode(
            title: 'Learn first',
            icon: Icons.menu_book,
            color: AppColors.accent,
            state: lesson == null ? NodeState.soon : NodeState.open,
            onTap: lesson == null
                ? null
                : () => _open(LessonScreen(lesson: lesson)),
          ),
          for (var i = 0; i < topic.drills.length; i++) ...[
            // green line after a passed drill (the Learn node counts as done)
            _Connector(done: i == 0 || _stateOf(i - 1) == NodeState.passed),
            _PathNode(
              title: topic.drills[i].title,
              icon: Icons.play_arrow,
              color: AppColors.primary,
              state: _stateOf(i),
              onTap: () => _tapDrill(i),
            ),
          ],
        ],
      ),
    );
  }
}

/// A thin vertical line between two circles.
class _Connector extends StatelessWidget {
  const _Connector({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 4,
        height: 24,
        color: done ? AppColors.success : Colors.black26,
      ),
    );
  }
}

/// A round button with a title under it (used for Learn and for drills).
class _PathNode extends StatelessWidget {
  const _PathNode({
    required this.title,
    required this.icon,
    required this.color,
    required this.state,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color color;
  final NodeState state;

  /// null = nothing happens on tap.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    var circleColor = color;
    var circleIcon = icon;
    if (state == NodeState.passed) {
      circleColor = AppColors.success;
      circleIcon = Icons.check;
    } else if (state == NodeState.locked) {
      circleColor = Colors.black26;
      circleIcon = Icons.lock;
    } else if (state == NodeState.soon) {
      circleColor = Colors.black26;
    }

    // The circle and its title are both tappable.
    return Center(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: circleColor,
                child: Icon(circleIcon, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (state == NodeState.soon)
                const Text('Soon', style: TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }
}
