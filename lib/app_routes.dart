import 'package:material_ui/material_ui.dart';

import 'models/question.dart';
import 'models/route_args.dart';
import 'screens/exam_intro_screen.dart';
import 'screens/exam_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/question_bank_screen.dart';
import 'screens/question_detail_screen.dart';
import 'screens/question_form_screen.dart';
import 'screens/result_screen.dart';
import 'screens/review_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String questionBank = '/questions';
  static const String questionDetail = '/questions/detail';
  static const String questionForm = '/questions/form';
  static const String examIntro = '/exam/intro';
  static const String exam = '/exam';
  static const String examResult = '/exam/result';
  static const String examReview = '/exam/review';
  static const String history = '/history';
  static const String practice = '/practice';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final Widget page;

    switch (settings.name) {
      case home:
        page = const HomeScreen();
      case questionBank:
        final category = settings.arguments;
        page = QuestionBankScreen(
          initialCategory: category is QuestionCategory ? category : null,
        );
      case questionDetail:
        final args = settings.arguments;
        if (args is! QuestionDetailArgs) return _errorRoute(settings);
        page = QuestionDetailScreen(questionId: args.questionId);
      case questionForm:
        final args = settings.arguments;
        page = QuestionFormScreen(
          args: args is QuestionFormArgs ? args : const QuestionFormArgs(),
        );
      case examIntro:
        page = const ExamIntroScreen();
      case exam:
        page = const ExamScreen();
      case examResult:
        final args = settings.arguments;
        if (args is! ResultScreenArgs) return _errorRoute(settings);
        page = ResultScreen(args: args);
      case examReview:
        final args = settings.arguments;
        if (args is! ReviewScreenArgs) return _errorRoute(settings);
        page = ReviewScreen(args: args);
      case history:
        page = const HistoryScreen();
      case practice:
        page = const PracticeScreen();
      default:
        return _errorRoute(settings);
    }

    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) => page,
    );
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      settings: settings,
      builder: (context) {
        return Scaffold(
          appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
          body: const Center(
            child: Text('Rute tidak dikenali. Kembali ke beranda.'),
          ),
        );
      },
    );
  }
}
