import 'hijri_date.dart';

/// The Hijri date of the night, which comes before its day: the 21st night is
/// the evening before the 21st day. Until [turnsAt] the night is still today's.
/// Planning turns to the coming night at Fajr; recording waits for Maghrib.
HijriDate hijriNight(DateTime now, {required DateTime turnsAt, required int offset}) {
  final date = now.isBefore(turnsAt) ? now : DateTime(now.year, now.month, now.day + 1);
  return HijriDate.forDate(date, offset);
}
