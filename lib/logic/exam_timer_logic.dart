/// Hitung sisa waktu berbasis jam dinding, bukan counter detik, agar tetap
/// akurat saat aplikasi di-background (BR-3).
class ExamTimerLogic {
  const ExamTimerLogic({required this.startedAt, required this.duration});

  final DateTime startedAt;
  final Duration duration;

  DateTime get endsAt => startedAt.add(duration);

  /// Tidak pernah negatif; di-clamp ke Duration.zero.
  Duration remaining(DateTime now) {
    final value = endsAt.difference(now);
    return value.isNegative ? Duration.zero : value;
  }

  bool isExpired(DateTime now) => !now.isBefore(endsAt);

  /// Waktu terpakai, di-clamp ke durasi ujian.
  Duration elapsed(DateTime now) {
    final value = now.difference(startedAt);
    if (value.isNegative) return Duration.zero;
    return value > duration ? duration : value;
  }
}
