const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String arNum(Object value) {
  return value.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d == null ? c : _digits[d];
  }).join();
}

String twoDigits(int n) => arNum(n.toString().padLeft(2, '0'));

String formatTime(DateTime t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final suffix = t.hour < 12 ? 'ص' : 'م';
  return '${arNum(hour)}:${twoDigits(t.minute)} $suffix';
}

String formatCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  const sep = '‎ : ‎';
  return '${twoDigits(d.inHours)}$sep${twoDigits(d.inMinutes % 60)}$sep${twoDigits(d.inSeconds % 60)}';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
