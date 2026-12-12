import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/logic/exam_rules.dart';
import 'package:simteori/logic/score_calculator.dart';
import 'package:simteori/models/question.dart';

import 'helpers/fake_questions.dart';

void main() {
  group('ScoreCalculator.fromCounts (T1/T2)', () {
    test('T1: 30 soal, 21 benar -> 70.0 dan lulus', () {
      final summary = ScoreCalculator.fromCounts(
        total: 30,
        answered: 30,
        correct: 21,
      );

      expect(summary.scorePercent, 70.0);
      expect(summary.passed, isTrue);
      expect(summary.wrong, 9);
      expect(summary.unanswered, 0);
      expect(summary.incorrectTotal, 9);
    });

    test('T2: 30 soal, 20 benar -> 66.67 dan tidak lulus', () {
      final summary = ScoreCalculator.fromCounts(
        total: 30,
        answered: 30,
        correct: 20,
      );

      expect(summary.scorePercent, 66.67);
      expect(summary.passed, isFalse);
    });

    test('minCorrectToPass(30) == 21', () {
      expect(ExamRules.minCorrectToPass(30), 21);
    });
  });

  group('ScoreCalculator.evaluate (T3)', () {
    test('T3: 25 dijawab, 19 benar, 5 kosong dihitung salah', () {
      final questions = buildBank();
      final answers = <int, int>{};

      for (var index = 0; index < 25; index++) {
        answers[index] = index < 19 ? 0 : 1;
      }

      final summary = ScoreCalculator.evaluate(questions, answers);

      expect(summary.answered, 25);
      expect(summary.correct, 19);
      expect(summary.unanswered, 5);
      expect(summary.wrong, 6);
      expect(summary.incorrectTotal, 11);
      expect(summary.scorePercent, 63.33);
      expect(summary.passed, isFalse);
    });

    test('tidak ada jawaban -> skor 0 dan tidak lulus', () {
      final summary = ScoreCalculator.evaluate(buildBank(), <int, int>{});

      expect(summary.answered, 0);
      expect(summary.correct, 0);
      expect(summary.scorePercent, 0.0);
      expect(summary.passed, isFalse);
    });
  });

  group('Validasi input', () {
    test('correct > answered melempar ArgumentError', () {
      expect(
        () => ScoreCalculator.fromCounts(total: 30, answered: 20, correct: 21),
        throwsArgumentError,
      );
    });

    test('total 0 melempar ArgumentError', () {
      expect(
        () => ScoreCalculator.fromCounts(total: 0, answered: 0, correct: 0),
        throwsArgumentError,
      );
    });
  });

  group('Rincian per kategori', () {
    test('menghitung benar per kategori di ujian', () {
      final questions = buildBank();
      final answers = <int, int>{
        for (var index = 0; index < 30; index++) index: 0,
      };

      final breakdown = ScoreCalculator.categoryBreakdown(questions, answers);

      expect(breakdown[QuestionCategory.rambu]!.correct, 10);
      expect(breakdown[QuestionCategory.etika]!.correct, 10);
      expect(breakdown[QuestionCategory.prioritas]!.correct, 10);
      expect(breakdown[QuestionCategory.rambu]!.total, 10);
    });
  });
}
