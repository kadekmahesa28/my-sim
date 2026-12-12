import 'answer_record.dart';
import 'exam_result.dart';
import 'question.dart';

class QuestionDetailArgs {
  const QuestionDetailArgs({required this.questionId});

  final int questionId;
}

class QuestionFormArgs {
  const QuestionFormArgs({this.question, this.initialCategory});

  final Question? question;
  final QuestionCategory? initialCategory;
}

class ResultScreenArgs {
  const ResultScreenArgs({
    required this.result,
    this.answers,
    this.fromHistory = false,
  });

  final ExamResult result;
  final List<AnswerRecord>? answers;
  final bool fromHistory;
}

class ReviewScreenArgs {
  const ReviewScreenArgs({required this.answers});

  final List<AnswerRecord> answers;
}
