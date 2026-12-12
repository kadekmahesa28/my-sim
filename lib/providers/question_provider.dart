import 'package:material_ui/material_ui.dart';

import '../logic/exam_generator.dart';
import '../models/question.dart';
import '../services/question_repository.dart';
import 'load_state.dart';

class QuestionProvider extends ChangeNotifier {
  QuestionProvider(this._repository);

  final QuestionRepository _repository;

  LoadState _state = LoadState.idle;
  List<Question> _questions = <Question>[];
  String? _errorMessage;
  QuestionCategory? _filter;
  String _query = '';
  bool _saving = false;

  LoadState get state => _state;
  List<Question> get questions => _questions;
  String? get errorMessage => _errorMessage;
  QuestionCategory? get filter => _filter;
  String get query => _query;
  bool get isSaving => _saving;

  ReadinessResult get readiness => ExamGenerator.checkReadiness(_questions);

  int countFor(QuestionCategory category) =>
      _questions.where((question) => question.category == category).length;

  int get totalCount => _questions.length;

  List<Question> get filtered {
    Iterable<Question> result = _questions;
    final category = _filter;
    if (category != null) {
      result = result.where((question) => question.category == category);
    }
    final normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isNotEmpty) {
      result = result.where(
        (question) => question.text.toLowerCase().contains(normalizedQuery),
      );
    }
    return List<Question>.unmodifiable(result);
  }

  Question? byId(int id) {
    for (final question in _questions) {
      if (question.id == id) return question;
    }
    return null;
  }

  void setFilter(QuestionCategory? category) {
    if (_filter == category) return;
    _filter = category;
    notifyListeners();
  }

  void setQuery(String query) {
    if (_query == query) return;
    _query = query;
    notifyListeners();
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _questions = await _repository.getAll();
      _state = LoadState.loaded;
    } catch (error) {
      _state = LoadState.error;
      _errorMessage =
          'Gagal memuat bank soal. Periksa penyimpanan lalu coba lagi.';
    }
    notifyListeners();
  }

  Future<bool> add(Question question) async {
    _saving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final saved = await _repository.insert(question);
      _questions = <Question>[saved, ..._questions];
      _state = LoadState.loaded;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal menyimpan soal. Coba lagi.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> update(Question question) async {
    _saving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.update(question);
      final id = question.id;
      _questions = <Question>[
        question,
        ..._questions.where((item) => item.id != id),
      ];
      _state = LoadState.loaded;
      return true;
    } catch (error) {
      _errorMessage = 'Gagal memperbarui soal. Coba lagi.';
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(int id) async {
    _errorMessage = null;
    final previous = _questions;
    _questions = _questions
        .where((question) => question.id != id)
        .toList(growable: false);
    notifyListeners();

    try {
      await _repository.delete(id);
      return true;
    } catch (error) {
      _questions = previous;
      _errorMessage = 'Gagal menghapus soal. Coba lagi.';
      notifyListeners();
      return false;
    }
  }
}
