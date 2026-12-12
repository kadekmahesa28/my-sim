import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/answer_record.dart';
import '../models/exam_result.dart';
import '../services/result_repository.dart';
import 'load_state.dart';

class HistoryProvider extends ChangeNotifier {
  HistoryProvider(this._repository);

  final ResultRepository _repository;

  LoadState _state = LoadState.idle;
  List<ExamResult> _results = <ExamResult>[];
  String? _errorMessage;

  LoadState _answersState = LoadState.idle;
  List<AnswerRecord> _answers = <AnswerRecord>[];
  String? _answersError;
  int? _answersResultId;

  LoadState get state => _state;
  List<ExamResult> get results => _results;
  String? get errorMessage => _errorMessage;

  LoadState get answersState => _answersState;
  List<AnswerRecord> get answers => _answers;
  String? get answersError => _answersError;
  int? get answersResultId => _answersResultId;

  bool get isEmpty => _results.isEmpty;

  ExamResult? get latest => _results.isEmpty ? null : _results.first;

  int get attempts => _results.length;

  double get bestScore => _results.isEmpty
      ? 0
      : _results.map((result) => result.scorePercent).reduce(math.max);

  double get averageScore {
    if (_results.isEmpty) return 0;
    final total = _results.fold<double>(
      0,
      (sum, result) => sum + result.scorePercent,
    );
    return (total / _results.length * 100).round() / 100;
  }

  int get passedCount => _results.where((result) => result.passed).length;

  ExamResult? byId(int id) {
    for (final result in _results) {
      if (result.id == id) return result;
    }
    return null;
  }

  Future<void> load() async {
    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _results = await _repository.getAll();
      _state = LoadState.loaded;
    } catch (error) {
      _state = LoadState.error;
      _errorMessage = 'Gagal memuat riwayat skor. Coba lagi.';
    }
    notifyListeners();
  }

  Future<bool> delete(int id) async {
    final previous = _results;
    _results = _results
        .where((result) => result.id != id)
        .toList(growable: false);
    notifyListeners();

    try {
      await _repository.delete(id);
      return true;
    } catch (error) {
      _results = previous;
      _errorMessage = 'Gagal menghapus riwayat. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearAll() async {
    final previous = _results;
    _results = <ExamResult>[];
    notifyListeners();

    try {
      await _repository.clearAll();
      return true;
    } catch (error) {
      _results = previous;
      _errorMessage = 'Gagal menghapus semua riwayat. Coba lagi.';
      notifyListeners();
      return false;
    }
  }

  Future<void> loadAnswers(int resultId) async {
    if (_answersResultId == resultId && _answersState == LoadState.loaded) {
      return;
    }

    _answersResultId = resultId;
    _answersState = LoadState.loading;
    _answersError = null;
    _answers = <AnswerRecord>[];
    notifyListeners();

    try {
      _answers = await _repository.getAnswers(resultId);
      _answersState = LoadState.loaded;
    } catch (error) {
      _answersState = LoadState.error;
      _answersError = 'Gagal memuat pembahasan. Coba lagi.';
    }
    notifyListeners();
  }
}
