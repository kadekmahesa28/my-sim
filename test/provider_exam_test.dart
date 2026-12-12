import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/providers/exam_provider.dart';

import 'helpers/fake_questions.dart';
import 'helpers/fake_repositories.dart';

void main() {
  test('ExamProvider memilih 30 soal, menyimpan jawaban, dan finish', () async {
    final repository = FakeResultRepository();
    final provider = ExamProvider(repository: repository);

    provider.start(buildBank(rambu: 15, etika: 15, prioritas: 15));

    expect(provider.totalQuestions, 30);
    expect(provider.answeredCount, 0);
    expect(provider.currentIndex, 0);

    provider.selectAnswer(0);
    expect(provider.answeredCount, 1);
    provider.next();
    expect(provider.currentIndex, 1);

    await provider.finish();

    expect(provider.isFinished, isTrue);
    expect(provider.lastResult, isNotNull);
    expect(provider.lastResult!.totalQuestions, 30);
    expect(provider.lastResult!.answeredCount, 1);
    expect(provider.lastAnswers, hasLength(30));
    expect(repository.results, hasLength(1));
    expect(repository.answersByResult[provider.lastResult!.id], hasLength(30));

    provider.dispose();
  });

  test('finish bersifat idempotent', () async {
    final repository = FakeResultRepository();
    final provider = ExamProvider(repository: repository)
      ..start(buildBank(rambu: 15, etika: 15, prioritas: 15));

    await Future.wait(<Future<void>>[provider.finish(), provider.finish()]);

    expect(repository.results, hasLength(1));
    provider.dispose();
  });
}
