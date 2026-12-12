class ExamResult {
  const ExamResult({
    this.id,
    this.mode = 'simulasi',
    required this.startedAt,
    required this.finishedAt,
    required this.durationSeconds,
    required this.totalQuestions,
    required this.answeredCount,
    required this.correctCount,
    required this.scorePercent,
    required this.passed,
    required this.timedOut,
  });

  final int? id;
  final String mode;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int durationSeconds;
  final int totalQuestions;
  final int answeredCount;
  final int correctCount;
  final double scorePercent;
  final bool passed;
  final bool timedOut;

  ExamResult copyWith({
    int? id,
    String? mode,
    DateTime? startedAt,
    DateTime? finishedAt,
    int? durationSeconds,
    int? totalQuestions,
    int? answeredCount,
    int? correctCount,
    double? scorePercent,
    bool? passed,
    bool? timedOut,
  }) {
    return ExamResult(
      id: id ?? this.id,
      mode: mode ?? this.mode,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      answeredCount: answeredCount ?? this.answeredCount,
      correctCount: correctCount ?? this.correctCount,
      scorePercent: scorePercent ?? this.scorePercent,
      passed: passed ?? this.passed,
      timedOut: timedOut ?? this.timedOut,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'mode': mode,
      'started_at': startedAt.toIso8601String(),
      'finished_at': finishedAt.toIso8601String(),
      'duration_seconds': durationSeconds,
      'total_questions': totalQuestions,
      'answered_count': answeredCount,
      'correct_count': correctCount,
      'score_percent': scorePercent,
      'passed': passed ? 1 : 0,
      'timed_out': timedOut ? 1 : 0,
    };
  }

  factory ExamResult.fromMap(Map<String, Object?> map) {
    return ExamResult(
      id: map['id'] as int?,
      mode: map['mode'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      finishedAt: DateTime.parse(map['finished_at'] as String),
      durationSeconds: map['duration_seconds'] as int,
      totalQuestions: map['total_questions'] as int,
      answeredCount: map['answered_count'] as int,
      correctCount: map['correct_count'] as int,
      scorePercent: (map['score_percent'] as num).toDouble(),
      passed: _toBool(map['passed']),
      timedOut: _toBool(map['timed_out']),
    );
  }

  static bool _toBool(Object? value) => value == true || value == 1;
}
