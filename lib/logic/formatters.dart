const List<String> _namaBulan = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Format persen Indonesia. Bilangan bulat tampil tanpa desimal,
/// selebihnya dua desimal dengan koma: 70% dan 66,67%.
String formatPercent(double value) {
  final rounded = (value * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) {
    return '${rounded.toStringAsFixed(0)}%';
  }
  return '${rounded.toStringAsFixed(2).replaceAll('.', ',')}%';
}

/// Format mm:ss, mis. 29:59. Durasi negatif menjadi 00:00.
String formatMmSs(Duration duration) {
  final totalSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}

String _dua(int value) => value.toString().padLeft(2, '0');

String formatDateShort(DateTime date) =>
    '${date.day} ${_namaBulan[date.month - 1]} ${date.year}';

String formatDateTimeShort(DateTime date) =>
    '${formatDateShort(date)}, ${_dua(date.hour)}:${_dua(date.minute)}';

String formatNumber(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}$buffer';
}
