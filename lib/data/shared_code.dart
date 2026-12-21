// Code that is shown in more than one lesson card or drill.

/// Recursive factorial (Recursion lesson cards 2 and 3, flip drill).
const List<String> factCodeLines = [
  'int fact(int n) {',
  '  if (n <= 1) return 1;',
  '  return n * fact(n - 1);',
  '}',
];

/// Binary search (Searching lesson cards 2 and 4, flip and drag drills).
const List<String> binarySearchCodeLines = [
  'int low = 0;',
  'int high = a.length - 1;',
  'while (low <= high) {',
  '  int mid = (low + high) ~/ 2;',
  '  if (a[mid] == target) return mid;',
  '  if (a[mid] < target) low = mid + 1;',
  '  else high = mid - 1;',
  '}',
  'return -1;',
];

/// Binary search tree lookup (Data structures lesson card 1, flip drill).
const List<String> bstFindCodeLines = [
  'Node? find(Node? node, int target) {',
  '  if (node == null) return null;',
  '  if (node.value == target) return node;',
  '  if (target < node.value) return find(node.left, target);',
  '  return find(node.right, target);',
  '}',
];

/// Min-heap insert (Data structures lesson card 3, flip drill step 3).
const List<String> heapInsertCodeLines = [
  'void insert(List<int> heap, int value) {',
  '  heap.add(value);',
  '  int i = heap.length - 1;',
  '  while (i > 0 && heap[i] < heap[(i - 1) ~/ 2]) {',
  '    swap(heap, i, (i - 1) ~/ 2);',
  '    i = (i - 1) ~/ 2;',
  '  }',
  '}',
];
