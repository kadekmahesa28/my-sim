import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../logic/exam_generator.dart';
import '../logic/exam_rules.dart';
import '../logic/exam_timer_logic.dart';
import '../logic/score_calculator.dart';
import '../models/answer_record.dart';
import '../models/exam_result.dart';
import '../models/question.dart';
import '../services/result_repository.dart';

class ExamProvider extends ChangeNotifier {
  ExamProvider({
    required ResultRepository repository,
    DateTime Function()? clock,
  }) : _repository = repository, // ignore: prefer_initializing_formals
       _clock = clock ?? DateTime.now;

  final ResultRepository _repository;
  final DateTime Function() _clock;

  List<Question> _questions = <Question>[];
  Map<int, int> _answers = <int, int>{};
  int _currentIndex = 0;
  ExamTimerLogic? _timerLogic;
  Duration _remaining = ExamRules.duration;
  Timer? _ticker;
  DateTime? _startedAt;
  bool _isFinished = false;
  bool _timedOut = false;
  bool _isSavingResult = false;
  String? _saveError;
  ExamResult? _lastResult;
  List<AnswerRecord> _lastAnswers = <AnswerRecord>[];

  List<Question> get questions => _questions;
  Map<int, int> get answers => Map<int, int>.unmodifiable(_answers);
  int get currentIndex => _currentIndex;
  Duration get remaining => _remaining;
  DateTime? get startedAt => _startedAt;
  bool get isFinished => _isFinished;
  bool get timedOut => _timedOut;
  bool get isSavingResult => _isSavingResult;
  String? get saveError => _saveError;
  ExamResult? get lastResult => _lastResult;
  List<AnswerRecord> get lastAnswers => _lastAnswers;

  bool get isActive => _questions.isNotEmpty && !_isFinished;
  int get totalQuestions => _questions.length;
  int get answeredCount => _answers.length;
  int get unansweredCount => totalQuestions - answeredCount;
  Set<int> get answeredIndexes => _answers.keys.toSet();

  Question? get currentQuestion {
    if (_currentIndex < 0 || _currentIndex >= _questions.length) return null;
    return _questions[_currentIndex];
  }

  int? get currentAnswer => _answers[_currentIndex];

  /// Memulai sesi baru. Melempar InsufficientQuestionsException jika bank
  /// tidak memenuhi syarat (BR-2).
  void start(List<Question> bank, {Random? random}) {
    final generated = ExamGenerator.generate(bank, random: random);
    _ticker?.cancel();
    _ticker = null;

    _questions = generated;
    _answers = <int, int>{};
    _currentIndex = 0;
    _isFinished = false;
    _timedOut = false;
    _isSavingResult = false;
    _saveError = null;
    _lastResult = null;
    _lastAnswers = <AnswerRecord>[];
    _startedAt = _clock();
    _timerLogic = ExamTimerLogic(
      startedAt: _startedAt!,
      duration: ExamRules.duration,
    );
    _remaining = ExamRules.duration;

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void _tick() {
    final logic = _timerLogic;
    if (_isFinished || logic == null) return;

    final now = _clock();
    final remaining = logic.remaining(now);
    if (remaining != _remaining) {
      _remaining = remaining;
      notifyListeners();
    }

    if (logic.isExpired(now)) {
      unawaited(finish(timedOut: true));
    }
  }

  void selectAnswer(int optionIndex) {
    if (!isActive || optionIndex < 0 || optionIndex > 3) return;
    _answers[_currentIndex] = optionIndex;
    notifyListeners();
  }

  void clearAnswer() {
    if (!isActive) return;
    if (_answers.remove(_currentIndex) != null) notifyListeners();
  }

  void goTo(int index) {
    if (!isActive || index < 0 || index >= _questions.length) return;
    if (_currentIndex == index) return;
    _currentIndex = index;
    notifyListeners();
  }

  void next() {
    if (!isActive || _currentIndex >= _questions.length - 1) return;
    _currentIndex++;
    notifyListeners();
  }

  void prev() {
    if (!isActive || _currentIndex <= 0) return;
    _currentIndex--;
    notifyListeners();
  }

  /// Idempotent: aman dipanggil timer dan tombol Selesai bersamaan.
  Future<void> finish({bool timedOut = false}) async {
    if (_isFinished || _questions.isEmpty) return;

    _isFinished = true;
    _timedOut = timedOut;
    _ticker?.cancel();
    _ticker = null;

    final now = _clock();
    _remaining = _timerLogic?.remaining(now) ?? Duration.zero;

    final summary = ScoreCalculator.evaluate(_questions, _answers);
    final elapsed = _timerLogic?.elapsed(now) ?? Duration.zero;
    final result = ExamResult(
      startedAt: _startedAt ?? now,
      finishedAt: now,
      durationSeconds: elapsed.inSeconds,
      totalQuestions: summary.total,
      answeredCount: summary.answered,
      correctCount: summary.correct,
      scorePercent: summary.scorePercent,
      passed: summary.passed,
      timedOut: timedOut,
    );

    final records = List<AnswerRecord>.generate(_questions.length, (index) {
      final question = _questions[index];
      return AnswerRecord(
        resultId: 0,
        orderNo: index + 1,
        questionId: question.id,
        questionText: question.text,
        options: question.options,
        correctIndex: question.correctIndex,
        category: question.category,
        explanation: question.explanation,
        selectedIndex: _answers[index],
      );
    });

    _isSavingResult = true;
    _saveError = null;
    notifyListeners();

    try {
      final saved = await _repository.saveResult(result, records);
      _lastResult = saved.result;
      _lastAnswers = saved.answers;
    } catch (error) {
      _saveError = 'Hasil gagal disimpan ke riwayat.';
      _lastResult = result;
      _lastAnswers = List<AnswerRecord>.unmodifiable(records);
    } finally {
      _isSavingResult = false;
      notifyListeners();
    }
  }

  /// Membatalkan sesi tanpa menyimpan riwayat.
  void cancel() {
    _ticker?.cancel();
    _ticker = null;
    _questions = <Question>[];
    _answers = <int, int>{};
    _currentIndex = 0;
    _timerLogic = null;
    _startedAt = null;
    _remaining = ExamRules.duration;
    _isFinished = false;
    _timedOut = false;
    _isSavingResult = false;
    _saveError = null;
    _lastResult = null;
    _lastAnswers = <AnswerRecord>[];
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _ticker = null;
    super.dispose();
  }
}
