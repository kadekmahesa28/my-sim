import 'package:simteori/models/answer_record.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/question.dart';
import 'package:simteori/services/question_repository.dart';
import 'package:simteori/services/result_repository.dart';

class FakeQuestionRepository implements QuestionRepository {
  FakeQuestionRepository([List<Question>? questions])
    : _questions = List<Question>.of(questions ?? const <Question>[]);

  final List<Question> _questions;
  int _nextId = 1000;

  @override
  Future<List<Question>> getAll() async {
    final sorted = List<Question>.of(_questions)
      ..sort((a, b) {
        final byDate = b.updatedAt.compareTo(a.updatedAt);
        if (byDate != 0) return byDate;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      });
    return List<Question>.unmodifiable(sorted);
  }

  @override
  Future<Question?> getById(int id) async {
    for (final question in _questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  @override
  Future<Question> insert(Question question) async {
    final saved = question.copyWith(id: _nextId++);
    _questions.insert(0, saved);
    return saved;
  }

  @override
  Future<void> update(Question question) async {
    final index = _questions.indexWhere((item) => item.id == question.id);
    if (index >= 0) _questions[index] = question;
  }

  @override
  Future<void> delete(int id) async {
    _questions.removeWhere((question) => question.id == id);
  }

  @override
  Future<int> count() async => _questions.length;
}

class FakeResultRepository implements ResultRepository {
  final List<ExamResult> results = <ExamResult>[];
  final Map<int, List<AnswerRecord>> answersByResult =
      <int, List<AnswerRecord>>{};
  int _nextId = 1;

  @override
  Future<({ExamResult result, List<AnswerRecord> answers})> saveResult(
    ExamResult result,
    List<AnswerRecord> answers,
  ) async {
    final id = _nextId++;
    final savedResult = result.copyWith(id: id);
    final savedAnswers = answers
        .map((answer) => answer.copyWith(resultId: id))
        .toList(growable: false);
    results.insert(0, savedResult);
    answersByResult[id] = savedAnswers;
    return (result: savedResult, answers: savedAnswers);
  }

  @override
  Future<List<ExamResult>> getAll() async =>
      List<ExamResult>.unmodifiable(results);

  @override
  Future<ExamResult?> getById(int id) async {
    for (final result in results) {
      if (result.id == id) return result;
    }
    return null;
  }

  @override
  Future<List<AnswerRecord>> getAnswers(int resultId) async =>
      List<AnswerRecord>.unmodifiable(
        answersByResult[resultId] ?? const <AnswerRecord>[],
      );

  @override
  Future<void> delete(int id) async {
    results.removeWhere((result) => result.id == id);
    answersByResult.remove(id);
  }

  @override
  Future<void> clearAll() async {
    results.clear();
    answersByResult.clear();
  }
}
