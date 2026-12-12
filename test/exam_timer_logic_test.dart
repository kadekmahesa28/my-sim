import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/logic/exam_timer_logic.dart';

void main() {
  final startedAt = DateTime(2026, 12, 11, 13, 0);
  final timer = ExamTimerLogic(
    startedAt: startedAt,
    duration: const Duration(minutes: 30),
  );

  test('sisa 20 menit setelah 10 menit dan belum kedaluwarsa', () {
    final now = startedAt.add(const Duration(minutes: 10));

    expect(timer.remaining(now), const Duration(minutes: 20));
    expect(timer.isExpired(now), isFalse);
    expect(timer.elapsed(now), const Duration(minutes: 10));
  });

  test('tepat 30 menit -> kedaluwarsa dan sisa nol', () {
    final now = startedAt.add(const Duration(minutes: 30));

    expect(timer.isExpired(now), isTrue);
    expect(timer.remaining(now), Duration.zero);
    expect(timer.elapsed(now), const Duration(minutes: 30));
  });

  test('lebih dari 30 menit -> sisa tetap nol dan elapsed di-clamp', () {
    final now = startedAt.add(const Duration(minutes: 31));

    expect(timer.remaining(now), Duration.zero);
    expect(timer.elapsed(now), const Duration(minutes: 30));
  });

  test('waktu sebelum mulai tidak menghasilkan negatif', () {
    final now = startedAt.subtract(const Duration(minutes: 1));

    expect(timer.elapsed(now), Duration.zero);
    expect(timer.remaining(now), const Duration(minutes: 31));
  });
}
