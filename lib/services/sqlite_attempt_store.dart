import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/attempt_record.dart';
import 'attempt_store.dart';
import 'settings_store.dart';

/// Keeps attempts in a SQLite database on the phone (offline).
/// Tables are described in docs/PLAN.md (Storage).
class SqliteAttemptStore implements AttemptStore, SettingsStore {
  Future<Database>? _database;

  /// Opens the database the first time it is needed, then reuses it.
  Future<Database> get _db => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'fliptapcode.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE attempts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            drill_id TEXT,
            topic TEXT,
            passed INTEGER,
            correct INTEGER,
            wrong INTEGER,
            seconds INTEGER,
            xp INTEGER,
            created_at INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE step_results(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            attempt_id INTEGER,
            skill TEXT,
            correct INTEGER
          )
        ''');
        await _createSettingsTable(db);
      },
      // Old phones have version 1: only ADD the settings table, keep all data.
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSettingsTable(db);
        }
      },
    );
  }

  Future<void> _createSettingsTable(Database db) {
    return db.execute(
      'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT)',
    );
  }

  @override
  Future<void> saveAttempt(AttemptRecord attempt) async {
    final db = await _db;
    // One transaction: either the attempt and all its steps are saved,
    // or nothing is.
    await db.transaction((txn) async {
      final attemptId = await txn.insert('attempts', {
        'drill_id': attempt.drillId,
        'topic': attempt.topicId,
        'passed': attempt.passed ? 1 : 0,
        'correct': attempt.correct,
        'wrong': attempt.wrong,
        'seconds': attempt.seconds,
        'xp': attempt.xp,
        'created_at': attempt.createdAt.millisecondsSinceEpoch,
      });
      for (final step in attempt.steps) {
        await txn.insert('step_results', {
          'attempt_id': attemptId,
          'skill': step.skill,
          'correct': step.correct ? 1 : 0,
        });
      }
    });
  }

  @override
  Future<List<AttemptRecord>> loadAttempts() async {
    final db = await _db;
    final rows = await db.query('attempts', orderBy: 'created_at ASC, id ASC');
    final attempts = <AttemptRecord>[];
    for (final row in rows) {
      final stepRows = await db.query(
        'step_results',
        where: 'attempt_id = ?',
        whereArgs: [row['id']],
        orderBy: 'id ASC',
      );
      attempts.add(
        AttemptRecord(
          drillId: row['drill_id'] as String,
          topicId: row['topic'] as String,
          passed: row['passed'] == 1,
          correct: row['correct'] as int,
          wrong: row['wrong'] as int,
          seconds: row['seconds'] as int,
          xp: row['xp'] as int,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row['created_at'] as int,
          ),
          steps: [
            for (final s in stepRows)
              StepResult(
                skill: s['skill'] as String,
                correct: s['correct'] == 1,
              ),
          ],
        ),
      );
    }
    return attempts;
  }

  @override
  Future<void> clearAll() async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('step_results');
      await txn.delete('attempts');
    });
  }

  @override
  Future<String?> getSetting(String key) async {
    final db = await _db;
    final rows = await db.query('settings', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String?;
  }

  @override
  Future<void> setSetting(String key, String value) async {
    final db = await _db;
    await db.insert(
      'settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace, // INSERT OR REPLACE
    );
  }
}
