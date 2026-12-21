import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simteori/main.dart';
import 'package:simteori/models/exam_result.dart';
import 'package:simteori/models/question.dart';
import 'package:simteori/providers/history_provider.dart';
import 'package:simteori/providers/question_provider.dart';
import 'package:simteori/providers/theme_provider.dart';
import 'package:simteori/screens/question_bank_screen.dart';
import 'package:simteori/screens/settings_screen.dart';
import 'package:simteori/theme/app_theme.dart';
import 'package:simteori/widgets/floating_nav_bar.dart';
import 'package:simteori/widgets/neu/neu_pressable.dart';

import 'helpers/fake_questions.dart';
import 'helpers/fake_repositories.dart';

void _setPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

ExamResult _sampleResult() {
  return ExamResult(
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
  );
}

Widget _settingsApp({
  required ThemeProvider themeProvider,
  required HistoryProvider historyProvider,
}) {
  return MultiProvider(
    providers: <ChangeNotifierProvider<dynamic>>[
      ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider),
      ChangeNotifierProvider<HistoryProvider>.value(value: historyProvider),
    ],
    child: MaterialApp(
      theme: buildAppTheme(Brightness.light),
      locale: const Locale('id', 'ID'),
      supportedLocales: const <Locale>[Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const SettingsScreen(embedded: true),
    ),
  );
}

void main() {
  testWidgets('Pengaturan: tema, versi, aturan, dan hapus riwayat', (
    tester,
  ) async {
    _setPhoneSize(tester);
    final resultRepository = FakeResultRepository()
      ..results.add(_sampleResult());
    final themeProvider = ThemeProvider();
    final historyProvider = HistoryProvider(resultRepository);

    await tester.pumpWidget(
      _settingsApp(
        themeProvider: themeProvider,
        historyProvider: historyProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.textContaining('Versi '), findsOneWidget);
    expect(find.text('Tema tampilan'), findsOneWidget);
    expect(find.text('Sistem'), findsOneWidget);
    expect(find.text('Terang'), findsOneWidget);
    expect(find.text('Gelap'), findsOneWidget);
    expect(find.text('Aturan simulasi'), findsOneWidget);
    expect(find.text('30 soal (10 per kategori)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(themeProvider.mode, ThemeMode.dark);

    await tester.tap(find.text('Terang'));
    await tester.pumpAndSettle();
    expect(themeProvider.mode, ThemeMode.light);

    await tester.scrollUntilVisible(
      find.text('Hapus semua riwayat skor'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus semua riwayat skor'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus semua riwayat?'), findsOneWidget);
    await tester.tap(find.text('Hapus semua'));
    await tester.pumpAndSettle();

    expect(historyProvider.results, isEmpty);
    expect(resultRepository.results, isEmpty);
    expect(find.text('Semua riwayat dihapus.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shell: bottom nav melayang, tab, dan tombol pengaturan', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    _setPhoneSize(tester);

    await tester.pumpWidget(
      SimTeoriApp(
        questionRepository: FakeQuestionRepository(buildBank()),
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Simulasi Ujian'), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.byTooltip('Pengaturan'), findsNothing);

    Finder navItem(String label) => find.descendant(
      of: find.byType(FloatingNavBar),
      matching: find.text(label),
    );

    final prominentItem = tester.getSize(
      find
          .ancestor(of: navItem('Latihan'), matching: find.byType(NeuPressable))
          .first,
    );
    final regularItem = tester.getSize(
      find
          .ancestor(of: navItem('Beranda'), matching: find.byType(NeuPressable))
          .first,
    );
    expect(prominentItem.height, greaterThan(regularItem.height + 16));
    expect(prominentItem.width, greaterThan(regularItem.width));

    for (final label in <String>[
      'Beranda',
      'Bank Soal',
      'Latihan',
      'Riwayat',
      'Pengaturan',
    ]) {
      expect(navItem(label), findsOneWidget);
    }

    await tester.tap(navItem('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Tema tampilan'), findsOneWidget);
    expect(find.textContaining('Versi '), findsOneWidget);

    await tester.tap(find.text('Gelap'));
    await tester.pumpAndSettle();
    expect(
      tester.element(find.byType(SettingsScreen)).read<ThemeProvider>().mode,
      ThemeMode.dark,
    );

    await tester.tap(navItem('Riwayat'));
    await tester.pumpAndSettle();
    expect(find.text('Riwayat Skor'), findsOneWidget);
    expect(find.text('Belum ada riwayat'), findsOneWidget);

    await tester.tap(navItem('Bank Soal'));
    await tester.pumpAndSettle();
    expect(find.text('Semua · 30'), findsOneWidget);
    expect(find.text('Simulasi Ujian'), findsNothing);

    await tester.tap(navItem('Beranda'));
    await tester.pumpAndSettle();
    expect(find.text('Simulasi Ujian'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Rambu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rambu'));
    await tester.pumpAndSettle();
    expect(
      tester
          .element(find.byType(QuestionBankScreen))
          .read<QuestionProvider>()
          .filter,
      QuestionCategory.rambu,
    );
    expect(find.text('Semua · 30'), findsOneWidget);
    expect(find.textContaining('Pertanyaan nomor'), findsWidgets);

    await tester.tap(navItem('Latihan'));
    await tester.pumpAndSettle();
    expect(find.text('Pilih kategori'), findsOneWidget);

    await tester.tap(find.text('Rambu'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsNothing);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(find.text('Pilih kategori'), findsOneWidget);

    await tester.tap(navItem('Beranda'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 800));
    await tester.pumpAndSettle();
    expect(find.text('Simulasi Ujian'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('beranda: shortcut Tambah Soal membuka form soal', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(360, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      SimTeoriApp(
        questionRepository: FakeQuestionRepository(buildBank()),
        resultRepository: FakeResultRepository(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tambah Soal'), findsOneWidget);
    expect(find.text('Latihan per Kategori'), findsOneWidget);

    final addQuestionTop = tester.getTopLeft(find.text('Tambah Soal')).dy;
    final categoryTop = tester.getTopLeft(find.text('Prioritas')).dy;
    final practiceTop = tester.getTopLeft(find.text('Latihan per Kategori')).dy;
    expect(addQuestionTop, greaterThan(categoryTop));
    expect(addQuestionTop, lessThan(practiceTop));

    await tester.tap(find.text('Tambah Soal'));
    await tester.pumpAndSettle();

    expect(find.text('Simpan Soal'), findsOneWidget);
    expect(find.text('Kategori'), findsOneWidget);
    expect(find.text('Pertanyaan'), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsNothing);

    await tester.tap(find.byTooltip('Kembali'));
    await tester.pumpAndSettle();

    expect(find.text('Simulasi Ujian'), findsOneWidget);
    expect(find.byType(FloatingNavBar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
