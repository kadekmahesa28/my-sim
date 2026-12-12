import '../models/question.dart';
import 'database_service.dart';

class QuestionRepository {
  QuestionRepository(this._databaseService);

  final DatabaseService _databaseService;

  Future<List<Question>> getAll() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'questions',
      orderBy: 'updated_at DESC, id DESC',
    );
    return rows.map(Question.fromMap).toList(growable: false);
  }

  Future<Question?> getById(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'questions',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Question.fromMap(rows.first);
  }

  Future<Question> insert(Question question) async {
    final db = await _databaseService.database;
    final map = question.toMap()..remove('id');
    final id = await db.insert('questions', map);
    return question.copyWith(id: id);
  }

  Future<void> update(Question question) async {
    final id = question.id;
    if (id == null) {
      throw ArgumentError('Question.id wajib ada saat update');
    }
    final db = await _databaseService.database;
    final map = question.toMap()..remove('id');
    final affected = await db.update(
      'questions',
      map,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    if (affected == 0) {
      throw StateError('Soal dengan id $id tidak ditemukan');
    }
  }

  Future<void> delete(int id) async {
    final db = await _databaseService.database;
    await db.delete('questions', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<int> count() async {
    final db = await _databaseService.database;
    final result = await db.rawQuery('SELECT COUNT(*) AS total FROM questions');
    return (result.first['total'] as num?)?.toInt() ?? 0;
  }
}
