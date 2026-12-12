import 'package:simteori/models/question.dart';

final DateTime fakeDate = DateTime(2026, 12, 11, 13, 5);

Question buildQuestion({
  required int id,
  QuestionCategory category = QuestionCategory.rambu,
  int correctIndex = 0,
  String? text,
}) {
  return Question(
    id: id,
    text: text ?? 'Pertanyaan nomor $id untuk kategori ${category.label}?',
    options: const <String>[
      'Pilihan jawaban A',
      'Pilihan jawaban B',
      'Pilihan jawaban C',
      'Pilihan jawaban D',
    ],
    correctIndex: correctIndex,
    category: category,
    explanation: 'Pembahasan soal nomor $id.',
    createdAt: fakeDate,
    updatedAt: fakeDate,
  );
}

/// Membuat bank soal dengan id unik berurutan.
List<Question> buildBank({int rambu = 10, int etika = 10, int prioritas = 10}) {
  final questions = <Question>[];
  var nextId = 1;

  for (var i = 0; i < rambu; i++) {
    questions.add(
      buildQuestion(id: nextId++, category: QuestionCategory.rambu),
    );
  }
  for (var i = 0; i < etika; i++) {
    questions.add(
      buildQuestion(id: nextId++, category: QuestionCategory.etika),
    );
  }
  for (var i = 0; i < prioritas; i++) {
    questions.add(
      buildQuestion(id: nextId++, category: QuestionCategory.prioritas),
    );
  }

  return questions;
}
