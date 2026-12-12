import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'seed_questions.dart';

class DatabaseService {
  DatabaseService({this.databaseName = 'simteori.db'});

  final String databaseName;
  Database? _database;
  Future<Database>? _opening;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) return existing;

    final opening = _opening;
    if (opening != null) return opening;

    final future = _open();
    _opening = future;
    try {
      final db = await future;
      _database = db;
      return db;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _open() async {
    final folder = await getDatabasesPath();
    final path = p.join(folder, databaseName);

    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createSchema(db);
        await _seed(db);
      },
    );
  }

  Future<void> _createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE questions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        option_a TEXT NOT NULL,
        option_b TEXT NOT NULL,
        option_c TEXT NOT NULL,
        option_d TEXT NOT NULL,
        correct_index INTEGER NOT NULL CHECK(correct_index BETWEEN 0 AND 3),
        category TEXT NOT NULL,
        explanation TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exam_results(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        mode TEXT NOT NULL,
        started_at TEXT NOT NULL,
        finished_at TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        total_questions INTEGER NOT NULL,
        answered_count INTEGER NOT NULL,
        correct_count INTEGER NOT NULL,
        score_percent REAL NOT NULL,
        passed INTEGER NOT NULL,
        timed_out INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE exam_answers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        result_id INTEGER NOT NULL
          REFERENCES exam_results(id) ON DELETE CASCADE,
        order_no INTEGER NOT NULL,
        question_id INTEGER,
        question_text TEXT NOT NULL,
        options_json TEXT NOT NULL,
        correct_index INTEGER NOT NULL,
        category TEXT NOT NULL,
        explanation TEXT NOT NULL,
        selected_index INTEGER
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_questions_category ON questions(category)',
    );
    await db.execute(
      'CREATE INDEX idx_exam_answers_result ON exam_answers(result_id)',
    );
  }

  Future<void> _seed(Database db) async {
    final batch = db.batch();
    for (final question in buildSeedQuestions()) {
      batch.insert('questions', question.toMap());
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final database = _database;
    _database = null;
    await database?.close();
  }
}
