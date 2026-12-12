import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:simteori/logic/exam_rules.dart';
import 'package:simteori/models/answer_record.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/question.dart';
import 'package:simteori/services/database_service.dart';
import 'package:simteori/services/question_repository.dart';
import 'package:simteori/services/result_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test(
    'database membuat skema, seed 38 soal, CRUD, dan simpan riwayat',
    () async {
      final databaseName =
          'simteori_test_${DateTime.now().microsecondsSinceEpoch}.db';
      final service = DatabaseService(databaseName: databaseName);
      final questionRepository = QuestionRepository(service);
      final resultRepository = ResultRepository(service);

      final questions = await questionRepository.getAll();
      expect(questions, hasLength(38));
      expect(
        questions.where((q) => q.category == QuestionCategory.rambu),
        hasLength(12),
      );
      expect(
        questions.where((q) => q.category == QuestionCategory.etika),
        hasLength(14),
      );
      expect(
        questions.where((q) => q.category == QuestionCategory.prioritas),
        hasLength(12),
      );

      final created = await questionRepository.insert(
        Question(
          text: 'Soal uji database yang cukup panjang?',
          options: const <String>['A', 'B', 'C', 'D'],
          correctIndex: 1,
          category: QuestionCategory.etika,
          explanation: 'Pembahasan uji database.',
          createdAt: DateTime(2026, 12, 11),
          updatedAt: DateTime(2026, 12, 11),
        ),
      );
      expect(created.id, isNotNull);

      await questionRepository.update(
        created.copyWith(
          text: 'Soal uji database setelah diperbarui?',
          updatedAt: DateTime(2026, 12, 12),
        ),
      );
      final loaded = await questionRepository.getById(created.id!);
      expect(loaded?.text, 'Soal uji database setelah diperbarui?');

      final records = List<AnswerRecord>.generate(ExamRules.totalQuestions, (
        index,
      ) {
        final question = questions[index];
        return AnswerRecord(
          resultId: 0,
          orderNo: index + 1,
          questionId: question.id,
          questionText: question.text,
          options: question.options,
          correctIndex: question.correctIndex,
          category: question.category,
          explanation: question.explanation,
          selectedIndex: index < 21 ? question.correctIndex : null,
        );
      });
      final result = ExamResult(
        startedAt: DateTime(2026, 12, 11, 12),
        finishedAt: DateTime(2026, 12, 11, 12, 24),
        durationSeconds: 1440,
        totalQuestions: 30,
        answeredCount: 21,
        correctCount: 21,
        scorePercent: 70,
        passed: true,
        timedOut: false,
      );

      final saved = await resultRepository.saveResult(result, records);
      expect(saved.result.id, isNotNull);
      expect(saved.answers, hasLength(30));
      expect(
        saved.answers.every((answer) => answer.resultId == saved.result.id),
        isTrue,
      );

      final history = await resultRepository.getAll();
      expect(history, hasLength(1));
      expect(history.first.id, saved.result.id);
      expect(history.first.passed, isTrue);

      final savedAnswers = await resultRepository.getAnswers(saved.result.id!);
      expect(savedAnswers, hasLength(30));
      expect(savedAnswers.first.orderNo, 1);

      await resultRepository.delete(saved.result.id!);
      expect(await resultRepository.getAll(), isEmpty);
      expect(await resultRepository.getAnswers(saved.result.id!), isEmpty);

      await questionRepository.delete(created.id!);
      expect(await questionRepository.getById(created.id!), isNull);

      await service.close();
      final path = p.join(await getDatabasesPath(), databaseName);
      await deleteDatabase(path);
    },
  );
}
