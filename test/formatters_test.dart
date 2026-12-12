import 'package:flutter_test/flutter_test.dart';
import 'package:simteori/logic/formatters.dart';

void main() {
  test('formatPercent memakai koma desimal Indonesia', () {
    expect(formatPercent(66.67), '66,67%');
    expect(formatPercent(70), '70%');
    expect(formatPercent(63.33), '63,33%');
    expect(formatPercent(0), '0%');
  });

  test('formatMmSs memakai dua digit menit dan detik', () {
    expect(formatMmSs(const Duration(minutes: 29, seconds: 59)), '29:59');
    expect(formatMmSs(const Duration(minutes: 30)), '30:00');
    expect(formatMmSs(const Duration(seconds: 65)), '01:05');
    expect(formatMmSs(const Duration(seconds: -3)), '00:00');
  });

  test('format tanggal Bahasa Indonesia', () {
    final date = DateTime(2026, 12, 11, 13, 5);
    expect(formatDateShort(date), '11 Des 2026');
    expect(formatDateTimeShort(date), '11 Des 2026, 13:05');
  });
}
