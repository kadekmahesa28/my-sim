enum QuestionCategory {
  rambu('Rambu'),
  etika('Etika'),
  prioritas('Prioritas');

  const QuestionCategory(this.label);

  final String label;

  static QuestionCategory fromName(String name) =>
      QuestionCategory.values.firstWhere((category) => category.name == name);
}

class Question {
  const Question({
    this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.category,
    required this.explanation,
    required this.createdAt,
    required this.updatedAt,
  }) : assert(options.length == 4, 'Question harus punya tepat 4 pilihan');

  final int? id;
  final String text;
  final List<String> options;
  final int correctIndex;
  final QuestionCategory category;
  final String explanation;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get correctLetter => String.fromCharCode(65 + correctIndex);

  Question copyWith({
    int? id,
    String? text,
    List<String>? options,
    int? correctIndex,
    QuestionCategory? category,
    String? explanation,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Question(
      id: id ?? this.id,
      text: text ?? this.text,
      options: options ?? this.options,
      correctIndex: correctIndex ?? this.correctIndex,
      category: category ?? this.category,
      explanation: explanation ?? this.explanation,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'text': text,
      'option_a': options[0],
      'option_b': options[1],
      'option_c': options[2],
      'option_d': options[3],
      'correct_index': correctIndex,
      'category': category.name,
      'explanation': explanation,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Question.fromMap(Map<String, Object?> map) {
    return Question(
      id: map['id'] as int?,
      text: map['text'] as String,
      options: <String>[
        map['option_a'] as String,
        map['option_b'] as String,
        map['option_c'] as String,
        map['option_d'] as String,
      ],
      correctIndex: map['correct_index'] as int,
      category: QuestionCategory.fromName(map['category'] as String),
      explanation: map['explanation'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }
}
