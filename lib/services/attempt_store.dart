import '../models/attempt_record.dart';

/// Where finished attempts are kept. The screens only know this abstract
/// class, not SQLite (the "Dependency Inversion" idea from the course):
/// the real app plugs in SqliteAttemptStore, the tests plug in
/// InMemoryAttemptStore.
abstract class AttemptStore {
  /// Saves one attempt together with its step results.
  Future<void> saveAttempt(AttemptRecord attempt);

  /// All saved attempts, oldest first.
  Future<List<AttemptRecord>> loadAttempts();

  /// Deletes everything (used later by "Reset progress").
  Future<void> clearAll();
}

/// Set once in main() (or in a test's setUp) before any screen is shown.
late AttemptStore attemptStore;

/// Keeps attempts in a plain list. Used by the tests; nothing is saved to disk.
class InMemoryAttemptStore implements AttemptStore {
  final List<AttemptRecord> _attempts = [];

  @override
  Future<void> saveAttempt(AttemptRecord attempt) async {
    _attempts.add(attempt);
  }

  @override
  Future<List<AttemptRecord>> loadAttempts() async {
    return List.of(_attempts); // a copy, so callers cannot change our list
  }

  @override
  Future<void> clearAll() async {
    _attempts.clear();
  }
}
