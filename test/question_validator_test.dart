import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/logic/question_validator.dart';
import 'package:simteori/models/question.dart';

void main() {
  test('pertanyaan kosong dan terlalu pendek', () {
    expect(
      QuestionValidator.validateQuestionText('   '),
      'Pertanyaan wajib diisi',
    );
    expect(
      QuestionValidator.validateQuestionText('Pendek'),
      'Pertanyaan minimal 10 karakter',
    );
    expect(
      QuestionValidator.validateQuestionText('Apa arti rambu STOP?'),
      isNull,
    );
  });

  test('pilihan tidak boleh sama (case-insensitive dan trim)', () {
    expect(
      QuestionValidator.validateOptionsUnique(<String>[
        'Berhenti',
        'berhenti ',
        'Jalan',
        'Melambat',
      ]),
      'Pilihan jawaban tidak boleh sama',
    );
    expect(
      QuestionValidator.validateOptionsUnique(<String>[
        'Berhenti',
        'Jalan',
        'Melambat',
        'Menyalip',
      ]),
      isNull,
    );
  });

  test('pilihan wajib diisi dengan label yang benar', () {
    expect(QuestionValidator.validateOption('', 'A'), 'Pilihan A wajib diisi');
    expect(QuestionValidator.validateOption('Berhenti', 'B'), isNull);
  });

  test('kunci jawaban dan kategori wajib dipilih', () {
    expect(QuestionValidator.validateCorrectIndex(null), 'Pilih kunci jawaban');
    expect(QuestionValidator.validateCorrectIndex(0), isNull);
    expect(QuestionValidator.validateCategory(null), 'Pilih kategori');
    expect(QuestionValidator.validateCategory(QuestionCategory.rambu), isNull);
  });

  test('pembahasan wajib diisi', () {
    expect(
      QuestionValidator.validateExplanation(' '),
      'Pembahasan wajib diisi',
    );
    expect(
      QuestionValidator.validateExplanation('Rambu STOP berarti berhenti.'),
      isNull,
    );
  });
}
