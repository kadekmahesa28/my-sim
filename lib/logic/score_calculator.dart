import '../models/answer_record.dart';
import '../models/question.dart';
import 'exam_rules.dart';

class ScoreSummary {
  const ScoreSummary({
    required this.total,
    required this.answered,
    required this.correct,
    required this.scorePercent,
    required this.passed,
  });

  final int total;
  final int answered;
  final int correct;

  /// Dijawab tetapi salah.
  int get wrong => answered - correct;

  /// Soal kosong (tidak dijawab) dihitung salah (BR-4).
  int get unanswered => total - answered;

  /// Salah + kosong; dipakai sebagai penyebut tampilan rincian.
  int get incorrectTotal => total - correct;

  final double scorePercent;
  final bool passed;
}

class CategoryScore {
  const CategoryScore({required this.correct, required this.total});

  final int correct;
  final int total;

  double get percent => ScoreCalculator.percent(correct, total);
}

class ScoreCalculator {
  ScoreCalculator._();

  static double percent(int correct, int total) {
    if (total <= 0) {
      throw ArgumentError.value(total, 'total', 'Total soal harus > 0');
    }
    if (correct < 0 || correct > total) {
      throw ArgumentError.value(correct, 'correct', 'Jumlah benar tidak valid');
    }
    return (correct * 10000 / total).round() / 100;
  }

  /// BR-5: lulus memakai perbandingan integer jumlah benar.
  static bool isPassed(int correct, int total) =>
      correct >= ExamRules.minCorrectToPass(total);

  /// Hitung ringkasan dari daftar soal dan peta jawaban.
  /// answers: key = index soal, value = index pilihan; tanpa key = kosong.
  static ScoreSummary evaluate(
    List<Question> questions,
    Map<int, int> answers,
  ) {
    if (questions.isEmpty) {
      throw ArgumentError.value(
        questions,
        'questions',
        'Daftar soal tidak boleh kosong',
      );
    }

    var answered = 0;
    var correct = 0;
    for (var index = 0; index < questions.length; index++) {
      final selected = answers[index];
      if (selected == null) continue;
      answered++;
      if (selected == questions[index].correctIndex) correct++;
    }

    return fromCounts(
      total: questions.length,
      answered: answered,
      correct: correct,
    );
  }

  /// BR-4, BR-5, BR-6: penyebut selalu total, lulus dari integer, skor 2 desimal.
  static ScoreSummary fromCounts({
    required int total,
    required int answered,
    required int correct,
  }) {
    if (total <= 0) {
      throw ArgumentError.value(total, 'total', 'Total soal harus > 0');
    }
    if (answered < 0 || answered > total) {
      throw ArgumentError.value(
        answered,
        'answered',
        'Jumlah dijawab harus 0..total',
      );
    }
    if (correct < 0 || correct > answered) {
      throw ArgumentError.value(
        correct,
        'correct',
        'Jumlah benar harus 0..answered',
      );
    }

    return ScoreSummary(
      total: total,
      answered: answered,
      correct: correct,
      scorePercent: percent(correct, total),
      passed: isPassed(correct, total),
    );
  }

  /// Rincian benar per kategori untuk satu sesi ujian (dipakai S7).
  static Map<QuestionCategory, CategoryScore> categoryBreakdown(
    List<Question> questions,
    Map<int, int> answers,
  ) {
    final correct = <QuestionCategory, int>{
      for (final category in QuestionCategory.values) category: 0,
    };
    final totals = <QuestionCategory, int>{
      for (final category in QuestionCategory.values) category: 0,
    };

    for (var index = 0; index < questions.length; index++) {
      final question = questions[index];
      totals[question.category] = totals[question.category]! + 1;
      if (answers[index] == question.correctIndex) {
        correct[question.category] = correct[question.category]! + 1;
      }
    }

    return <QuestionCategory, CategoryScore>{
      for (final category in QuestionCategory.values)
        category: CategoryScore(
          correct: correct[category]!,
          total: totals[category]!,
        ),
    };
  }

  /// Rincian per kategori dari snapshot jawaban (dipakai S7 mode riwayat).
  static Map<QuestionCategory, CategoryScore> categoryBreakdownFromRecords(
    List<AnswerRecord> records,
  ) {
    final correct = <QuestionCategory, int>{
      for (final category in QuestionCategory.values) category: 0,
    };
    final totals = <QuestionCategory, int>{
      for (final category in QuestionCategory.values) category: 0,
    };

    for (final record in records) {
      totals[record.category] = totals[record.category]! + 1;
      if (record.isCorrect) {
        correct[record.category] = correct[record.category]! + 1;
      }
    }

    return <QuestionCategory, CategoryScore>{
      for (final category in QuestionCategory.values)
        category: CategoryScore(
          correct: correct[category]!,
          total: totals[category]!,
        ),
    };
  }
}
