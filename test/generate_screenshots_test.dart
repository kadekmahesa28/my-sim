import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simteori/models/answer_record.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/question.dart';
import 'package:simteori/models/route_args.dart';
import 'package:simteori/providers/exam_provider.dart';
import 'package:simteori/providers/history_provider.dart';
import 'package:simteori/providers/navigation_provider.dart';
import 'package:simteori/providers/practice_provider.dart';
import 'package:simteori/providers/question_provider.dart';
import 'package:simteori/providers/theme_provider.dart';
import 'package:simteori/screens/exam_screen.dart';
import 'package:simteori/screens/history_screen.dart';
import 'package:simteori/screens/main_shell.dart';
import 'package:simteori/screens/practice_screen.dart';
import 'package:simteori/screens/question_bank_screen.dart';
import 'package:simteori/screens/question_form_screen.dart';
import 'package:simteori/screens/result_screen.dart';
import 'package:simteori/screens/review_screen.dart';
import 'package:simteori/screens/settings_screen.dart';
import 'package:simteori/services/seed_questions.dart';
import 'package:simteori/theme/app_theme.dart';
import 'package:simteori/widgets/neu/neu_option_tile.dart';

import 'helpers/fake_repositories.dart';

final bool _enabled = Platform.environment['GENERATE_SCREENSHOTS'] == '1';
final GlobalKey _boundaryKey = GlobalKey();
final DateTime _now = DateTime(2026, 12, 11, 13, 5);

Future<void> _loadFonts() async {
  for (final weight in <int>[400, 500, 600, 700, 800]) {
    final loader = FontLoader('Plus Jakarta Sans')
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$weight.ttf'));
    await loader.load();
  }

  final iconFile = File(
    r'C:\src\flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf',
  );
  if (iconFile.existsSync()) {
    final bytes = await iconFile.readAsBytes();
    final loader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

List<Question> _seedWithIds() {
  final seeds = buildSeedQuestions(now: _now);
  return <Question>[
    for (var index = 0; index < seeds.length; index++)
      seeds[index].copyWith(id: index + 1),
  ];
}

List<ExamResult> _historyResults() {
  return <ExamResult>[
    ExamResult(
      id: 4,
      startedAt: DateTime(2026, 12, 11, 12, 41),
      finishedAt: DateTime(2026, 12, 11, 13, 5),
      durationSeconds: 1440,
      totalQuestions: 30,
      answeredCount: 27,
      correctCount: 21,
      scorePercent: 70,
      passed: true,
      timedOut: false,
    ),
    ExamResult(
      id: 3,
      startedAt: DateTime(2026, 12, 10, 9, 0),
      finishedAt: DateTime(2026, 12, 10, 9, 25),
      durationSeconds: 1508,
      totalQuestions: 30,
      answeredCount: 30,
      correctCount: 24,
      scorePercent: 80,
      passed: true,
      timedOut: false,
    ),
    ExamResult(
      id: 2,
      startedAt: DateTime(2026, 12, 9, 19, 0),
      finishedAt: DateTime(2026, 12, 9, 19, 28),
      durationSeconds: 1692,
      totalQuestions: 30,
      answeredCount: 30,
      correctCount: 17,
      scorePercent: 56.67,
      passed: false,
      timedOut: false,
    ),
    ExamResult(
      id: 1,
      startedAt: DateTime(2026, 12, 8, 16, 0),
      finishedAt: DateTime(2026, 12, 8, 16, 26),
      durationSeconds: 1575,
      totalQuestions: 30,
      answeredCount: 30,
      correctCount: 22,
      scorePercent: 73.33,
      passed: true,
      timedOut: true,
    ),
  ];
}

List<Question> _examQuestions() {
  final seeds = _seedWithIds();
  return <Question>[
    ...seeds
        .where((question) => question.category == QuestionCategory.rambu)
        .take(10),
    ...seeds
        .where((question) => question.category == QuestionCategory.etika)
        .take(10),
    ...seeds
        .where((question) => question.category == QuestionCategory.prioritas)
        .take(10),
  ];
}

List<AnswerRecord> _answerRecords({int resultId = 1}) {
  final questions = _examQuestions();
  final selected = <int, int?>{};
  for (var index = 0; index < 30; index++) {
    final isCorrect =
        (index < 8) ||
        (index >= 10 && index < 17) ||
        (index >= 20 && index < 26);
    final isWrong =
        index == 8 || index == 9 || (index >= 17 && index < 20) || index == 26;
    selected[index] = isCorrect
        ? questions[index].correctIndex
        : isWrong
        ? (questions[index].correctIndex + 1) % 4
        : null;
  }

  return List<AnswerRecord>.generate(30, (index) {
    final question = questions[index];
    return AnswerRecord(
      id: index + 1,
      resultId: resultId,
      orderNo: index + 1,
      questionId: question.id,
      questionText: question.text,
      options: question.options,
      correctIndex: question.correctIndex,
      category: question.category,
      explanation: question.explanation,
      selectedIndex: selected[index],
    );
  });
}

Widget _app({
  required Widget home,
  required FakeQuestionRepository questionRepository,
  required FakeResultRepository resultRepository,
  Brightness brightness = Brightness.light,
  ExamProvider? examProvider,
}) {
  return RepaintBoundary(
    key: _boundaryKey,
    child: MultiProvider(
      key: UniqueKey(),
      providers: <ChangeNotifierProvider<dynamic>>[
        ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
        ChangeNotifierProvider<QuestionProvider>(
          create: (_) => QuestionProvider(questionRepository),
        ),
        if (examProvider != null)
          ChangeNotifierProvider<ExamProvider>.value(value: examProvider)
        else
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
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(brightness),
        locale: const Locale('id', 'ID'),
        supportedLocales: const <Locale>[Locale('id', 'ID')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              padding: const EdgeInsets.only(top: 24, bottom: 8),
              viewPadding: const EdgeInsets.only(top: 24, bottom: 8),
            ),
            child: child!,
          );
        },
        home: home,
      ),
    ),
  );
}

Future<void> _setPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1200));
}

Future<void> _capture(WidgetTester tester, String name) async {
  await tester.pump();
  final boundary =
      _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    final directory = Directory('docs/screenshots');
    if (!directory.existsSync()) directory.createSync(recursive: true);
    await File('docs/screenshots/$name.png')
        .writeAsBytes(data!.buffer.asUint8List());
  });
  debugPrint('screenshot: $name');
}

Future<void> _captureBoth(
  WidgetTester tester,
  String baseName,
  Widget Function(Brightness) build,
  FakeQuestionRepository questionRepository,
  FakeResultRepository resultRepository, {
  ExamProvider? examProvider,
  Future<void> Function(WidgetTester tester)? afterSettle,
}) async {
  await tester.pumpWidget(
    _app(
      home: build(Brightness.light),
      questionRepository: questionRepository,
      resultRepository: resultRepository,
      brightness: Brightness.light,
      examProvider: examProvider,
    ),
  );
  await _settle(tester);
  if (afterSettle != null) await afterSettle(tester);
  await _capture(tester, '$baseName-light');

  await tester.pumpWidget(
    _app(
      home: build(Brightness.dark),
      questionRepository: questionRepository,
      resultRepository: resultRepository,
      brightness: Brightness.dark,
      examProvider: examProvider,
    ),
  );
  await _settle(tester);
  if (afterSettle != null) await afterSettle(tester);
  await _capture(tester, '$baseName-dark');
}

void main() {
  setUpAll(() async {
    if (_enabled) await _loadFonts();
  });

  testWidgets('generate store screenshots', (tester) async {
    await _setPhone(tester);
    final questions = _seedWithIds();

    // Beranda
    final homeRepo = FakeResultRepository()..results.addAll(_historyResults());
    await _captureBoth(
      tester,
      'beranda',
      (_) => const MainShell(),
      FakeQuestionRepository(questions),
      homeRepo,
    );

    // Pengaturan
    final settingsRepo = FakeResultRepository()
      ..results.addAll(_historyResults());
    await _captureBoth(
      tester,
      'pengaturan',
      (_) => const SettingsScreen(embedded: true),
      FakeQuestionRepository(questions),
      settingsRepo,
    );

    // Bank Soal
    await _captureBoth(
      tester,
      'bank-soal',
      (_) => const QuestionBankScreen(),
      FakeQuestionRepository(questions),
      FakeResultRepository(),
    );

    // Form Soal (mode edit)
    await _captureBoth(
      tester,
      'form-soal',
      (_) =>
          QuestionFormScreen(args: QuestionFormArgs(question: questions.first)),
      FakeQuestionRepository(questions),
      FakeResultRepository(),
    );

    // Ujian
    var fakeNow = DateTime(2026, 12, 11, 12, 0);
    final examRepository = FakeResultRepository();
    final examProvider = ExamProvider(
      repository: examRepository,
      clock: () => fakeNow,
    );
    examProvider.start(questions, random: Random(42));
    fakeNow = fakeNow.add(const Duration(minutes: 5, seconds: 42));
    final stopIndex = examProvider.questions.indexWhere(
      (question) => question.text.contains('STOP'),
    );
    final targetIndex = stopIndex >= 0 ? stopIndex : 6;
    final skipped = <int>{targetIndex};
    for (var offset = 1; skipped.length < 9; offset++) {
      skipped.add((targetIndex + offset) % 30);
    }
    for (var index = 0; index < 30; index++) {
      if (skipped.contains(index)) continue;
      examProvider.goTo(index);
      examProvider.selectAnswer(index % 4);
    }
    examProvider.goTo(targetIndex);
    examProvider.selectAnswer(examProvider.currentQuestion!.correctIndex);

    await tester.pumpWidget(
      _app(
        home: const ExamScreen(),
        questionRepository: FakeQuestionRepository(questions),
        resultRepository: examRepository,
        examProvider: examProvider,
      ),
    );
    await tester.pump(const Duration(milliseconds: 1200));
    await _capture(tester, 'ujian-light');
    await tester.tap(find.text('Daftar Soal'));
    await _settle(tester);
    await _capture(tester, 'daftar-soal-light');
    await tester.tap(find.byTooltip('Tutup daftar soal'));
    await _settle(tester);
    await tester.pumpWidget(
      _app(
        home: const ExamScreen(),
        questionRepository: FakeQuestionRepository(questions),
        resultRepository: examRepository,
        brightness: Brightness.dark,
        examProvider: examProvider,
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await _capture(tester, 'ujian-dark');
    await tester.tap(find.text('Daftar Soal'));
    await _settle(tester);
    await _capture(tester, 'daftar-soal-dark');
    await tester.tap(find.byTooltip('Tutup daftar soal'));
    await _settle(tester);
    examProvider.cancel();

    // Hasil
    final answerRecords = _answerRecords();
    final result = _historyResults().first;
    await _captureBoth(
      tester,
      'hasil',
      (_) => ResultScreen(
        args: ResultScreenArgs(result: result, answers: answerRecords),
      ),
      FakeQuestionRepository(questions),
      FakeResultRepository(),
    );

    // Pembahasan
    await _captureBoth(
      tester,
      'pembahasan',
      (_) => ReviewScreen(args: ReviewScreenArgs(answers: answerRecords)),
      FakeQuestionRepository(questions),
      FakeResultRepository(),
      afterSettle: (tester) async {
        await tester.tap(find.text('Salah (6)'));
        await _settle(tester);
      },
    );

    // Riwayat
    final historyRepo = FakeResultRepository()
      ..results.addAll(_historyResults());
    await _captureBoth(
      tester,
      'riwayat',
      (_) => const HistoryScreen(),
      FakeQuestionRepository(questions),
      historyRepo,
    );

    // Latihan per kategori
    final practiceRepo = FakeResultRepository();
    await tester.pumpWidget(
      _app(
        home: const PracticeScreen(),
        questionRepository: FakeQuestionRepository(questions),
        resultRepository: practiceRepo,
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Rambu'));
    await _settle(tester);
    var practiceContext = tester.element(find.byType(PracticeScreen));
    var practice = Provider.of<PracticeProvider>(
      practiceContext,
      listen: false,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await _settle(tester);
    final correctOption = practice.currentQuestion!.correctIndex;
    await tester.ensureVisible(find.byType(NeuOptionTile).at(correctOption));
    await _settle(tester);
    await tester.tap(find.byType(NeuOptionTile).at(correctOption));
    await _settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -220));
    await _settle(tester);
    await _capture(tester, 'latihan-light');

    await tester.pumpWidget(
      _app(
        home: const PracticeScreen(),
        questionRepository: FakeQuestionRepository(questions),
        resultRepository: practiceRepo,
        brightness: Brightness.dark,
      ),
    );
    await _settle(tester);
    await tester.tap(find.text('Rambu'));
    await _settle(tester);
    practiceContext = tester.element(find.byType(PracticeScreen));
    practice = Provider.of<PracticeProvider>(practiceContext, listen: false);
    await tester.drag(find.byType(ListView).last, const Offset(0, -400));
    await _settle(tester);
    final darkCorrectOption = practice.currentQuestion!.correctIndex;
    await tester.ensureVisible(
      find.byType(NeuOptionTile).at(darkCorrectOption),
    );
    await _settle(tester);
    await tester.tap(find.byType(NeuOptionTile).at(darkCorrectOption));
    await _settle(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -220));
    await _settle(tester);
    await _capture(tester, 'latihan-dark');

    examProvider.dispose();
  }, skip: !_enabled);
}
