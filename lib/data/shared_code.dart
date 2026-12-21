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
