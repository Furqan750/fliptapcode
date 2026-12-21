import 'package:material_ui/material_ui.dart';

import '../../models/drill_step.dart';
import '../../services/drill_session.dart';

/// Order drill: drag the handles to put the logic steps in order, then press
/// Check. The screen shows the correct order in the feedback panel.
class OrderDrill extends StatefulWidget {
  const OrderDrill({super.key, required this.step, required this.onAnswered});

  final DrillStep step;
  final void Function(bool correct) onAnswered;

  @override
  State<OrderDrill> createState() => _OrderDrillState();
}

class _OrderDrillState extends State<OrderDrill> {
  // Option indexes in the order they are shown. Starts as the shuffled order.
  late final List<int> _order = List.generate(
    widget.step.options.length,
    (i) => i,
  );
  bool _answered = false;

  void _onReorder(int oldIndex, int newIndex) {
    if (_answered) return;
    setState(() {
      final moved = _order.removeAt(oldIndex);
      _order.insert(newIndex, moved);
    });
  }

  void _check() {
    if (_answered) return; // ignore extra taps
    setState(() => _answered = true);
    widget.onAnswered(checkOrder(widget.step, _order));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.step.instruction,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text('Hold the handle and drag to reorder.'),
        const SizedBox(height: 8),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: _onReorder,
          children: [
            for (var pos = 0; pos < _order.length; pos++)
              Padding(
                key: ValueKey(_order[pos]), // key follows the option
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Card(
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            widget.step.options[_order[pos]],
                            style: const TextStyle(fontSize: 17),
                          ),
                        ),
                      ),
                      ReorderableDragStartListener(
                        index: pos,
                        enabled: !_answered,
                        child: const Padding(
                          padding: EdgeInsets.all(14), // 48 px tap size
                          child: Icon(Icons.drag_handle),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _answered ? null : _check,
          child: const Text('Check'),
        ),
      ],
    );
  }
}
