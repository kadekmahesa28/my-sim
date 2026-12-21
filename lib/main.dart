import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_routes.dart';
import 'providers/exam_provider.dart';
import 'providers/history_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/practice_provider.dart';
import 'providers/question_provider.dart';
import 'providers/theme_provider.dart';
import 'services/database_service.dart';
import 'services/question_repository.dart';
import 'services/result_repository.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  final databaseService = DatabaseService();
  final questionRepository = QuestionRepository(databaseService);
  final resultRepository = ResultRepository(databaseService);

  runApp(
    SimTeoriApp(
      questionRepository: questionRepository,
      resultRepository: resultRepository,
    ),
  );
}

class SimTeoriApp extends StatelessWidget {
  const SimTeoriApp({
    super.key,
    required this.questionRepository,
    required this.resultRepository,
  });

  final QuestionRepository questionRepository;
  final ResultRepository resultRepository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider()..load(),
        ),
        ChangeNotifierProvider<QuestionProvider>(
          create: (_) => QuestionProvider(questionRepository),
        ),
        ChangeNotifierProvider<ExamProvider>(
          create: (_) => ExamProvider(repository: resultRepository),
        ),
        ChangeNotifierProvider<HistoryProvider>(
          create: (_) => HistoryProvider(resultRepository),
        ),
        ChangeNotifierProvider<PracticeProvider>(
          create: (_) => PracticeProvider(),
        ),
        ChangeNotifierProvider<NavigationProvider>(
          create: (_) => NavigationProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'SimTeori',
            debugShowCheckedModeBanner: false,
            theme: buildAppTheme(Brightness.light),
            darkTheme: buildAppTheme(Brightness.dark),
            themeMode: themeProvider.mode,
            themeAnimationDuration: const Duration(milliseconds: 250),
            locale: const Locale('id', 'ID'),
            supportedLocales: const <Locale>[Locale('id', 'ID')],
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            initialRoute: AppRoutes.home,
            onGenerateRoute: AppRoutes.onGenerateRoute,
            builder: (context, child) {
              final brightness = Theme.of(context).brightness;
              final palette = context.palette;
              final isDark = brightness == Brightness.dark;

              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                  statusBarBrightness: isDark
                      ? Brightness.dark
                      : Brightness.light,
                  systemNavigationBarColor: palette.background,
                  systemNavigationBarDividerColor: palette.background,
                  systemNavigationBarIconBrightness: isDark
                      ? Brightness.light
                      : Brightness.dark,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
          );
        },
      ),
    );
  }
}
