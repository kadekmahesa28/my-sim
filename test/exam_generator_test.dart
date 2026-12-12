import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/logic/exam_generator.dart';
import 'package:simteori/models/question.dart';

import 'helpers/fake_questions.dart';

void main() {
  group('Kesiapan bank soal (T4)', () {
    test('T4: rambu 8, etika 10, prioritas 10 -> tidak bisa mulai', () {
      final bank = buildBank(rambu: 8);
      final readiness = ExamGenerator.checkReadiness(bank);

      expect(readiness.canStart, isFalse);
      expect(readiness.shortages, <QuestionCategory, int>{
        QuestionCategory.rambu: 2,
      });
      expect(readiness.countFor(QuestionCategory.rambu), 8);
      expect(
        readiness.shortageMessage,
        'Soal kategori Rambu kurang 2 (ada 8, butuh 10).',
      );
      expect(
        () => ExamGenerator.generate(bank),
        throwsA(isA<InsufficientQuestionsException>()),
      );
    });
  });

  group('ExamGenerator.generate', () {
    test('menghasilkan 30 soal, 10 per kategori, id unik', () {
      final result = ExamGenerator.generate(
        buildBank(rambu: 15, etika: 15, prioritas: 15),
        random: Random(42),
      );

      expect(result, hasLength(30));
      expect(
        result.where((q) => q.category == QuestionCategory.rambu),
        hasLength(10),
      );
      expect(
        result.where((q) => q.category == QuestionCategory.etika),
        hasLength(10),
      );
      expect(
        result.where((q) => q.category == QuestionCategory.prioritas),
        hasLength(10),
      );
      expect(result.map((q) => q.id).toSet(), hasLength(30));
    });

    test('seed sama menghasilkan urutan identik (deterministik)', () {
      final bank = buildBank(rambu: 15, etika: 15, prioritas: 15);
      final first = ExamGenerator.generate(bank, random: Random(42));
      final second = ExamGenerator.generate(bank, random: Random(42));

      expect(first.map((q) => q.id).toList(), second.map((q) => q.id).toList());
    });

    test('seed berbeda menghasilkan urutan berbeda', () {
      final bank = buildBank(rambu: 15, etika: 15, prioritas: 15);
      final first = ExamGenerator.generate(bank, random: Random(1));
      final second = ExamGenerator.generate(bank, random: Random(2));

      expect(
        first.map((q) => q.id).toList(),
        isNot(second.map((q) => q.id).toList()),
      );
    });

    test('id duplikat di bank tetap tidak menghasilkan id ganda', () {
      final bank = buildBank(rambu: 15, etika: 15, prioritas: 15);
      final duplicated = <Question>[...bank, bank.first, bank[20]];

      final readiness = ExamGenerator.checkReadiness(duplicated);
      expect(readiness.canStart, isTrue);
      expect(readiness.countFor(QuestionCategory.rambu), 15);

      final result = ExamGenerator.generate(duplicated, random: Random(7));
      expect(result.map((q) => q.id).toSet(), hasLength(30));
    });
  });
}
