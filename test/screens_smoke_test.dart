import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:simteori/models/answer_record.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/route_args.dart';
import 'package:simteori/providers/exam_provider.dart';
import 'package:simteori/providers/history_provider.dart';
import 'package:simteori/providers/navigation_provider.dart';
import 'package:simteori/providers/practice_provider.dart';
import 'package:simteori/providers/question_provider.dart';
import 'package:simteori/providers/theme_provider.dart';
import 'package:simteori/screens/history_screen.dart';
import 'package:simteori/screens/home_screen.dart';
import 'package:simteori/screens/practice_screen.dart';
import 'package:simteori/screens/question_bank_screen.dart';
import 'package:simteori/screens/question_form_screen.dart';
import 'package:simteori/screens/result_screen.dart';
import 'package:simteori/theme/app_theme.dart';

import 'helpers/fake_questions.dart';
import 'helpers/fake_repositories.dart';

Widget _buildApp({
  required Widget child,
  required FakeQuestionRepository questionRepository,
  required FakeResultRepository resultRepository,
}) {
  return MultiProvider(
    providers: <ChangeNotifierProvider<dynamic>>[
      ChangeNotifierProvider<ThemeProvider>(create: (_) => ThemeProvider()),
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
    child: MaterialApp(
      theme: buildAppTheme(Brightness.light),
      locale: const Locale('id', 'ID'),
      supportedLocales: const <Locale>[Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    ),
  );
}

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Beranda tampil tanpa overflow dan memuat data', (tester) async {
    _setPhoneSize(tester);
    final questions = buildBank(rambu: 12, etika: 14, prioritas: 12);
    final questionRepository = FakeQuestionRepository(questions);
    final resultRepository = FakeResultRepository()
      ..results.add(
        ExamResult(
          id: 1,
          startedAt: fakeDate,
          finishedAt: fakeDate.add(const Duration(minutes: 24)),
          durationSeconds: 1440,
          totalQuestions: 30,
          answeredCount: 21,
          correctCount: 21,
          scorePercent: 70,
          passed: true,
          timedOut: false,
        ),
      );

    await tester.pumpWidget(
      _buildApp(
        child: const HomeScreen(),
        questionRepository: questionRepository,
        resultRepository: resultRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SimTeori'), findsOneWidget);
    expect(find.text('Simulasi Ujian'), findsOneWidget);
    expect(find.text('Mulai Simulasi'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Skor terakhir'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Perkembangan'), findsOneWidget);
    expect(find.text('Lihat riwayat'), findsOneWidget);
    expect(find.text('Skor terakhir'), findsOneWidget);
    expect(find.text('LULUS'), findsWidgets);
    expect(find.text('Menu'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Bank Soal, filter kategori, dan pencarian', (tester) async {
    _setPhoneSize(tester);
    final questionRepository = FakeQuestionRepository(buildBank());

    await tester.pumpWidget(
      _buildApp(
        child: const QuestionBankScreen(),
        questionRepository: questionRepository,
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Semua · 30'), findsOneWidget);
    expect(find.text('Rambu · 10'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Rambu · 10'));
    await tester.pumpAndSettle();
    expect(find.text('Rambu · 10'), findsOneWidget);
    expect(find.textContaining('Pertanyaan nomor'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hasil ujian menampilkan lulus, rincian, dan tombol', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final records = _buildAnswerRecords();
    final result = ExamResult(
      id: 1,
      startedAt: fakeDate,
      finishedAt: fakeDate.add(const Duration(minutes: 25)),
      durationSeconds: 1500,
      totalQuestions: 30,
      answeredCount: 26,
      correctCount: 21,
      scorePercent: 70,
      passed: true,
      timedOut: false,
    );

    await tester.pumpWidget(
      _buildApp(
        child: ResultScreen(
          args: ResultScreenArgs(result: result, answers: records),
        ),
        questionRepository: FakeQuestionRepository(buildBank()),
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('LULUS'), findsOneWidget);
    expect(find.text('21 dari 30 jawaban benar'), findsOneWidget);
    expect(find.text('Per Kategori'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pumpAndSettle();

    expect(find.text('Lihat Pembahasan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Riwayat kosong menampilkan empty state', (tester) async {
    _setPhoneSize(tester);

    await tester.pumpWidget(
      _buildApp(
        child: const HistoryScreen(),
        questionRepository: FakeQuestionRepository(buildBank()),
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada riwayat'), findsOneWidget);
    expect(find.text('Mulai Simulasi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tombol Simpan Soal tetap terlihat saat keyboard muncul', (
    tester,
  ) async {
    _setPhoneSize(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: const MediaQuery(
          data: MediaQueryData(
            size: Size(360, 640),
            viewInsets: EdgeInsets.only(bottom: 300),
          ),
          child: QuestionFormScreen(args: QuestionFormArgs()),
        ),
      ),
    );
    await tester.pump();

    final saveRect = tester.getRect(find.text('Simpan Soal'));
    expect(saveRect.bottom, lessThanOrEqualTo(341));
    expect(saveRect.top, greaterThan(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Latihan per kategori: pilih, jawab, lanjut', (tester) async {
    _setPhoneSize(tester);
    final questionRepository = FakeQuestionRepository(buildBank());

    await tester.pumpWidget(
      _buildApp(
        child: const PracticeScreen(),
        questionRepository: questionRepository,
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pilih kategori'), findsOneWidget);
    await tester.tap(find.text('Rambu'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Pilihan jawaban A'), findsOneWidget);

    await tester.tap(find.text('Pilihan jawaban A'));
    await tester.pumpAndSettle();

    expect(find.text('Benar'), findsOneWidget);

    await tester.drag(find.byType(ListView).last, const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('Pembahasan'), findsOneWidget);
    expect(find.text('Lanjut'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 10'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

List<AnswerRecord> _buildAnswerRecords() {
  final questions = buildBank();
  return List<AnswerRecord>.generate(30, (index) {
    final question = questions[index];
    final int? selected = index < 21
        ? question.correctIndex
        : index < 26
        ? (question.correctIndex + 1) % 4
        : null;
    return AnswerRecord(
      id: index + 1,
      resultId: 1,
      orderNo: index + 1,
      questionId: question.id,
      questionText: question.text,
      options: question.options,
      correctIndex: question.correctIndex,
      category: question.category,
      explanation: question.explanation,
      selectedIndex: selected,
    );
  });
}
