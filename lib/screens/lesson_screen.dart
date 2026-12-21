import 'package:material_ui/material_ui.dart';

import '../models/lesson.dart';
import '../theme/app_colors.dart';
import '../widgets/lesson_card_view.dart';

/// The lesson of a topic: swipeable cards, then a "Ready to practise?" page.
class LessonScreen extends StatefulWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  // all the cards plus the final "Ready to practise?" page
  int get _pageCount => widget.lesson.cards.length + 1;
  bool get _isLastPage => _page == _pageCount - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    _controller.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson.title)),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (page) => setState(() => _page = page),
              children: [
                for (final card in widget.lesson.cards)
                  LessonCardView(key: ValueKey(card.title), card: card),
                _buildReadyPage(),
              ],
            ),
          ),
          _buildDots(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _page > 0 ? () => _goTo(_page - 1) : null,
                    child: const Text('Back card'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isLastPage ? null : () => _goTo(_page + 1),
                    child: const Text('Next card'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < _pageCount; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _page ? 24 : 10,
            height: 10,
            decoration: BoxDecoration(
              color: i == _page ? AppColors.primary : Colors.black26,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
      ],
    );
  }

  Widget _buildReadyPage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.rocket_launch, size: 80, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text(
            'Ready to practise?',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Now try the drills. You can come back to this lesson at any time.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Start practice'),
          ),
        ],
      ),
    );
  }
}
