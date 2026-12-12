import '../models/answer_record.dart';
import '../models/exam_result.dart';
import 'database_service.dart';

class ResultRepository {
  ResultRepository(this._databaseService);

  final DatabaseService _databaseService;

  /// Menyimpan ringkasan hasil dan seluruh snapshot jawaban dalam satu
  /// transaksi agar riwayat tidak pernah setengah tersimpan.
  Future<({ExamResult result, List<AnswerRecord> answers})> saveResult(
    ExamResult result,
    List<AnswerRecord> answers,
  ) async {
    final db = await _databaseService.database;

    return db.transaction((transaction) async {
      final resultMap = result.toMap()..remove('id');
      final resultId = await transaction.insert('exam_results', resultMap);

      final savedAnswers = <AnswerRecord>[];
      for (final answer in answers) {
        final record = answer.copyWith(resultId: resultId);
        final map = record.toMap()..remove('id');
        final answerId = await transaction.insert('exam_answers', map);
        savedAnswers.add(record.copyWith(id: answerId));
      }

      return (
        result: result.copyWith(id: resultId),
        answers: List<AnswerRecord>.unmodifiable(savedAnswers),
      );
    });
  }

  Future<List<ExamResult>> getAll() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'exam_results',
      orderBy: 'finished_at DESC, id DESC',
    );
    return rows.map(ExamResult.fromMap).toList(growable: false);
  }

  Future<ExamResult?> getById(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'exam_results',
      where: 'id = ?',
      whereArgs: <Object?>[id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return ExamResult.fromMap(rows.first);
  }

  Future<List<AnswerRecord>> getAnswers(int resultId) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'exam_answers',
      where: 'result_id = ?',
      whereArgs: <Object?>[resultId],
      orderBy: 'order_no ASC',
    );
    return rows.map(AnswerRecord.fromMap).toList(growable: false);
  }

  Future<void> delete(int id) async {
    final db = await _databaseService.database;
    await db.delete('exam_results', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> clearAll() async {
    final db = await _databaseService.database;
    await db.delete('exam_results');
  }
}
