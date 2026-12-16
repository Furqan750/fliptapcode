/// The four kinds of drill. Each one uses a different gesture.
enum DrillType {
  flip, // choose True/False on a flip card
  drag, // drag a pointer onto an array cell or node
  order, // put logic steps in the right order
  bug; // tap the code line that breaks the logic

  /// Short name shown on the screen.
  String get label {
    switch (this) {
      case DrillType.flip:
        return 'Flip';
      case DrillType.drag:
        return 'Drag';
      case DrillType.order:
        return 'Order';
      case DrillType.bug:
        return 'Bug hunt';
    }
  }
}
