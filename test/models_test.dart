import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/models/answer_record.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/question.dart';

import 'helpers/fake_questions.dart';

void main() {
  test('Question round-trip lewat toMap/fromMap', () {
    final question = buildQuestion(
      id: 12,
      category: QuestionCategory.prioritas,
      correctIndex: 2,
    );

    final restored = Question.fromMap(question.toMap());

    expect(restored.id, 12);
    expect(restored.text, question.text);
    expect(restored.options, question.options);
    expect(restored.correctIndex, 2);
    expect(restored.category, QuestionCategory.prioritas);
    expect(restored.explanation, question.explanation);
    expect(restored.createdAt, question.createdAt);
    expect(restored.updatedAt, question.updatedAt);
  });

  test('ExamResult round-trip bool <-> integer', () {
    final result = ExamResult(
      id: 3,
      startedAt: fakeDate,
      finishedAt: fakeDate.add(const Duration(minutes: 24)),
      durationSeconds: 1440,
      totalQuestions: 30,
      answeredCount: 28,
      correctCount: 21,
      scorePercent: 70,
      passed: true,
      timedOut: false,
    );

    final map = result.toMap();
    expect(map['passed'], 1);
    expect(map['timed_out'], 0);

    final restored = ExamResult.fromMap(map);
    expect(restored.id, 3);
    expect(restored.passed, isTrue);
    expect(restored.timedOut, isFalse);
    expect(restored.scorePercent, 70);
    expect(restored.durationSeconds, 1440);
    expect(restored.mode, 'simulasi');
  });

  test('AnswerRecord snapshot round-trip, termasuk jawaban kosong', () {
    final record = AnswerRecord(
      id: 8,
      resultId: 3,
      orderNo: 7,
      questionId: 12,
      questionText: 'Apa arti rambu STOP?',
      options: const <String>['A', 'B', 'C', 'D'],
      correctIndex: 1,
      category: QuestionCategory.rambu,
      explanation: 'Rambu STOP wajib berhenti penuh.',
      selectedIndex: null,
    );

    final restored = AnswerRecord.fromMap(record.toMap());
    expect(restored.id, 8);
    expect(restored.resultId, 3);
    expect(restored.orderNo, 7);
    expect(restored.options, record.options);
    expect(restored.category, QuestionCategory.rambu);
    expect(restored.selectedIndex, isNull);
    expect(restored.isCorrect, isFalse);
    expect(restored.isAnswered, isFalse);

    final answered = record.copyWith(selectedIndex: 1);
    expect(answered.isCorrect, isTrue);
    expect(answered.isAnswered, isTrue);
  });

  test('copyWith Question mempertahankan nilai lain', () {
    final question = buildQuestion(id: 1);
    final updated = question.copyWith(text: 'Pertanyaan baru yang valid?');

    expect(updated.id, 1);
    expect(updated.text, 'Pertanyaan baru yang valid?');
    expect(updated.category, question.category);
    expect(updated.createdAt, question.createdAt);
  });
}
