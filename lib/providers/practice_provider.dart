import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/question.dart';

class PracticeProvider extends ChangeNotifier {
  List<Question> _questions = <Question>[];
  QuestionCategory? _category;
  int _currentIndex = 0;
  int? _selectedIndex;
  int _correctCount = 0;
  bool _finished = false;

  List<Question> get questions => _questions;
  QuestionCategory? get category => _category;
  int get currentIndex => _currentIndex;
  int? get selectedIndex => _selectedIndex;
  int get correctCount => _correctCount;
  bool get finished => _finished;
  bool get isAnswered => _selectedIndex != null;
  int get total => _questions.length;
  double get percent {
    if (_questions.isEmpty) return 0;
    return (_correctCount / _questions.length * 10000).round() / 100;
  }

  Question? get currentQuestion {
    if (_currentIndex < 0 || _currentIndex >= _questions.length) return null;
    return _questions[_currentIndex];
  }

  bool get currentIsCorrect =>
      isAnswered && _selectedIndex == currentQuestion?.correctIndex;

  void start(QuestionCategory category, List<Question> bank, {Random? random}) {
    final pool = bank
        .where((question) => question.category == category)
        .toList(growable: false);
    final shuffled = List<Question>.of(pool)..shuffle(random ?? Random());

    _category = category;
    _questions = List<Question>.unmodifiable(shuffled);
    _currentIndex = 0;
    _selectedIndex = null;
    _correctCount = 0;
    _finished = false;
    notifyListeners();
  }

  void select(int optionIndex) {
    if (isAnswered || _finished || optionIndex < 0 || optionIndex > 3) {
      return;
    }
    _selectedIndex = optionIndex;
    if (optionIndex == currentQuestion?.correctIndex) {
      _correctCount++;
    }
    notifyListeners();
  }

  void next() {
    if (!isAnswered || _finished) return;

    if (_currentIndex >= _questions.length - 1) {
      _finished = true;
    } else {
      _currentIndex++;
      _selectedIndex = null;
    }
    notifyListeners();
  }

  void restart() {
    if (_questions.isEmpty) return;
    _currentIndex = 0;
    _selectedIndex = null;
    _correctCount = 0;
    _finished = false;
    notifyListeners();
  }

  void reset() {
    _questions = <Question>[];
    _category = null;
    _currentIndex = 0;
    _selectedIndex = null;
    _correctCount = 0;
    _finished = false;
    notifyListeners();
  }
}
