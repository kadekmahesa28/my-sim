import '../models/question.dart';

/// Validator form soal; semua mengembalikan null saat valid sehingga bisa
/// langsung dipakai TextFormField.validator.
class QuestionValidator {
  QuestionValidator._();

  static const String questionRequired = 'Pertanyaan wajib diisi';
  static const String questionTooShort = 'Pertanyaan minimal 10 karakter';
  static const String optionsDuplicate = 'Pilihan jawaban tidak boleh sama';
  static const String correctIndexRequired = 'Pilih kunci jawaban';
  static const String categoryRequired = 'Pilih kategori';
  static const String explanationRequired = 'Pembahasan wajib diisi';

  static String? validateQuestionText(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return questionRequired;
    if (text.length < 10) return questionTooShort;
    return null;
  }

  static String? validateOption(String? value, String label) {
    if ((value ?? '').trim().isEmpty) {
      return 'Pilihan $label wajib diisi';
    }
    return null;
  }

  static String? validateOptionsUnique(List<String> options) {
    final normalized = options
        .map((option) => option.trim().toLowerCase())
        .toList(growable: false);
    final unique = normalized.toSet();
    if (unique.length != normalized.length) return optionsDuplicate;
    return null;
  }

  static String? validateCorrectIndex(int? value) {
    if (value == null || value < 0 || value > 3) {
      return correctIndexRequired;
    }
    return null;
  }

  static String? validateCategory(QuestionCategory? value) {
    if (value == null) return categoryRequired;
    return null;
  }

  static String? validateExplanation(String? value) {
    if ((value ?? '').trim().isEmpty) return explanationRequired;
    return null;
  }
}
