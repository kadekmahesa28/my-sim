import 'dart:convert';

import 'question.dart';

class AnswerRecord {
  const AnswerRecord({
    this.id,
    required this.resultId,
    required this.orderNo,
    this.questionId,
    required this.questionText,
    required this.options,
    required this.correctIndex,
    required this.category,
    required this.explanation,
    this.selectedIndex,
  }) : assert(options.length == 4, 'AnswerRecord harus punya 4 pilihan');

  final int? id;
  final int resultId;
  final int orderNo;
  final int? questionId;
  final String questionText;
  final List<String> options;
  final int correctIndex;
  final QuestionCategory category;
  final String explanation;
  final int? selectedIndex;

  bool get isCorrect => selectedIndex == correctIndex;

  bool get isAnswered => selectedIndex != null;

  String get correctLetter => String.fromCharCode(65 + correctIndex);

  AnswerRecord copyWith({
    int? id,
    int? resultId,
    int? orderNo,
    int? questionId,
    String? questionText,
    List<String>? options,
    int? correctIndex,
    QuestionCategory? category,
    String? explanation,
    int? selectedIndex,
    bool clearSelectedIndex = false,
  }) {
    return AnswerRecord(
      id: id ?? this.id,
      resultId: resultId ?? this.resultId,
      orderNo: orderNo ?? this.orderNo,
      questionId: questionId ?? this.questionId,
      questionText: questionText ?? this.questionText,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      category: category ?? this.category,
      explanation: explanation ?? this.explanation,
      selectedIndex: clearSelectedIndex
          ? null
          : selectedIndex ?? this.selectedIndex,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'result_id': resultId,
      'order_no': orderNo,
      'question_id': questionId,
      'question_text': questionText,
      'options_json': jsonEncode(options),
      'correct_index': correctIndex,
      'category': category.name,
      'explanation': explanation,
      'selected_index': selectedIndex,
    };
  }

  factory AnswerRecord.fromMap(Map<String, Object?> map) {
    final dynamic rawOptions = jsonDecode(map['options_json'] as String);
    return AnswerRecord(
      id: map['id'] as int?,
      resultId: map['result_id'] as int,
      orderNo: map['order_no'] as int,
      questionId: map['question_id'] as int?,
      questionText: map['question_text'] as String,
      options: List<String>.from(rawOptions as List<dynamic>),
      correctIndex: map['correct_index'] as int,
      category: QuestionCategory.fromName(map['category'] as String),
      explanation: map['explanation'] as String,
      selectedIndex: map['selected_index'] as int?,
    );
  }
}
