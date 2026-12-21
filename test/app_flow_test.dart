import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:simteori/main.dart';

import 'helpers/fake_questions.dart';
import 'helpers/fake_repositories.dart';

void main() {
  testWidgets('alur lengkap: ujian, hasil, beranda, dan riwayat', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final questionRepository = FakeQuestionRepository(
      buildBank(rambu: 12, etika: 12, prioritas: 12),
    );
    final resultRepository = FakeResultRepository();

    await tester.pumpWidget(
      SimTeoriApp(
        questionRepository: questionRepository,
        resultRepository: resultRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('SimTeori'), findsOneWidget);

    await tester.tap(find.text('Mulai Simulasi'));
    await tester.pumpAndSettle();
    expect(find.text('Persiapan Ujian'), findsOneWidget);

    await tester.tap(find.text('Mulai Ujian'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Soal 1 / 30'), findsOneWidget);

    await tester.tap(find.text('Pilihan jawaban A').first);
    await tester.pump();

    await tester.tap(find.text('Daftar Soal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Selesai').last);
    await tester.pumpAndSettle();

    expect(find.text('Selesaikan ujian?'), findsOneWidget);
    await tester.tap(find.text('Selesai').last);
    await tester.pumpAndSettle();

    expect(find.text('Hasil Ujian'), findsOneWidget);
    expect(find.text('TIDAK LULUS'), findsOneWidget);
    expect(resultRepository.results, hasLength(1));

    await tester.scrollUntilVisible(
      find.text('Kembali ke Beranda'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kembali ke Beranda'));
    await tester.pumpAndSettle();

    expect(find.text('SimTeori'), findsOneWidget);
    expect(find.text('Simulasi Ujian'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Skor terakhir'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Skor terakhir'), findsOneWidget);
    expect(find.text('TIDAK LULUS'), findsWidgets);

    await tester.tap(find.text('Riwayat'));
    await tester.pumpAndSettle();

    expect(find.text('Riwayat Skor'), findsOneWidget);
    expect(find.text('Percobaan terbaru'), findsOneWidget);
    expect(find.textContaining('/30 benar'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
