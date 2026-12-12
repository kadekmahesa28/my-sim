import '../models/question.dart';

/// Semua angka aturan bisnis berada di file ini (BR-1..BR-6).
class ExamRules {
  ExamRules._();

  static const int questionsPerCategory = 10;
  static const int durationMinutes = 30;
  static const int passPercent = 70;

  static int get totalQuestions =>
      questionsPerCategory * QuestionCategory.values.length;

  static Duration get duration => const Duration(minutes: durationMinutes);

  /// Jumlah benar minimal untuk lulus. Integer math, tanpa floating point.
  /// ceil(total * passPercent / 100) → 30 * 70 / 100 = 21
  static int minCorrectToPass(int total) => (total * passPercent + 99) ~/ 100;
}
