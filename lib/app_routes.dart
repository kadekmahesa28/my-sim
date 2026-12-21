import 'package:material_ui/material_ui.dart';

import 'models/question.dart';
import 'models/route_args.dart';
import 'screens/exam_intro_screen.dart';
import 'screens/exam_screen.dart';
import 'screens/history_screen.dart';
import 'screens/main_shell.dart';
import 'screens/practice_screen.dart';
import 'screens/question_bank_screen.dart';
import 'screens/question_detail_screen.dart';
import 'screens/question_form_screen.dart';
import 'screens/result_screen.dart';
import 'screens/review_screen.dart';
import 'screens/settings_screen.dart';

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
  static const String settings = '/settings';

  static Route<dynamic>? onGenerateRoute(RouteSettings routeSettings) {
    final Widget page;

    switch (routeSettings.name) {
      case home:
        page = const MainShell();
      case questionBank:
        final category = routeSettings.arguments;
        page = QuestionBankScreen(
          initialCategory: category is QuestionCategory ? category : null,
        );
      case questionDetail:
        final args = routeSettings.arguments;
        if (args is! QuestionDetailArgs) return _errorRoute(routeSettings);
        page = QuestionDetailScreen(questionId: args.questionId);
      case questionForm:
        final args = routeSettings.arguments;
        page = QuestionFormScreen(
          args: args is QuestionFormArgs ? args : const QuestionFormArgs(),
        );
      case examIntro:
        page = const ExamIntroScreen();
      case exam:
        page = const ExamScreen();
      case examResult:
        final args = routeSettings.arguments;
        if (args is! ResultScreenArgs) return _errorRoute(routeSettings);
        page = ResultScreen(args: args);
      case examReview:
        final args = routeSettings.arguments;
        if (args is! ReviewScreenArgs) return _errorRoute(routeSettings);
        page = ReviewScreen(args: args);
      case history:
        page = const HistoryScreen();
      case practice:
        page = const PracticeScreen();
      case settings:
        page = const SettingsScreen();
      default:
        return _errorRoute(routeSettings);
    }

    return MaterialPageRoute<dynamic>(
      settings: routeSettings,
      builder: (context) => page,
    );
  }

  static Route<dynamic> _errorRoute(RouteSettings routeSettings) {
    return MaterialPageRoute<dynamic>(
      settings: routeSettings,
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
