import 'dart:math';

import '../models/question.dart';
import 'exam_rules.dart';

/// Hasil pemeriksaan kesiapan bank soal (BR-1, BR-2).
class ReadinessResult {
  const ReadinessResult({required this.counts, required this.shortages});

  final Map<QuestionCategory, int> counts;
  final Map<QuestionCategory, int> shortages;

  bool get canStart => shortages.isEmpty;

  int countFor(QuestionCategory category) => counts[category] ?? 0;

  int shortageFor(QuestionCategory category) => shortages[category] ?? 0;

  /// Pesan siap pakai, mis. "Soal kategori Rambu kurang 2 (ada 8, butuh 10)."
  String get shortageMessage {
    final parts = <String>[];
    for (final category in QuestionCategory.values) {
      final shortage = shortages[category];
      if (shortage == null) continue;
      final have = countFor(category);
      parts.add(
        'Soal kategori ${category.label} kurang $shortage '
        '(ada $have, butuh ${ExamRules.questionsPerCategory}).',
      );
    }
    return parts.join(' ');
  }
}

class InsufficientQuestionsException implements Exception {
  const InsufficientQuestionsException(
    this.shortages, {
    this.counts = const {},
  });

  final Map<QuestionCategory, int> shortages;
  final Map<QuestionCategory, int> counts;

  @override
  String toString() {
    final readiness = ReadinessResult(counts: counts, shortages: shortages);
    return readiness.shortageMessage;
  }
}

class ExamGenerator {
  ExamGenerator._();

  static List<Question> _uniqueById(List<Question> bank) {
    final seenIds = <int>{};
    final unique = <Question>[];
    for (final question in bank) {
      final id = question.id;
      if (id == null || seenIds.add(id)) {
        unique.add(question);
      }
    }
    return unique;
  }

  /// Menghitung kesiapan memakai soal unik berdasarkan id (BR-1, BR-2).
  static ReadinessResult checkReadiness(List<Question> bank) {
    final unique = _uniqueById(bank);
    final counts = <QuestionCategory, int>{
      for (final category in QuestionCategory.values) category: 0,
    };
    for (final question in unique) {
      counts[question.category] = counts[question.category]! + 1;
    }

    final shortages = <QuestionCategory, int>{};
    for (final category in QuestionCategory.values) {
      final shortage = ExamRules.questionsPerCategory - counts[category]!;
      if (shortage > 0) shortages[category] = shortage;
    }

    return ReadinessResult(
      counts: Map<QuestionCategory, int>.unmodifiable(counts),
      shortages: Map<QuestionCategory, int>.unmodifiable(shortages),
    );
  }

  /// Memilih tepat 10 soal dari tiap kategori secara acak, tanpa duplikat,
  /// lalu mengacak urutan gabungan 30 soal (BR-1, BR-7, BR-8).
  static List<Question> generate(List<Question> bank, {Random? random}) {
    final rng = random ?? Random();
    final readiness = checkReadiness(bank);
    if (!readiness.canStart) {
      throw InsufficientQuestionsException(
        readiness.shortages,
        counts: readiness.counts,
      );
    }

    final unique = _uniqueById(bank);
    final selected = <Question>[];

    for (final category in QuestionCategory.values) {
      final pool = unique
          .where((question) => question.category == category)
          .toList(growable: false);
      final shuffled = List<Question>.of(pool)..shuffle(rng);
      selected.addAll(shuffled.take(ExamRules.questionsPerCategory));
    }

    selected.shuffle(rng);
    return List<Question>.unmodifiable(selected);
  }
}
