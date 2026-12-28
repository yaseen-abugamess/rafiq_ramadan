import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';

/// The app's current language, for code that has no BuildContext
/// (notifications, the home widget, number formatting).
class AppLang {
  AppLang._();

  static Locale locale = const Locale('ar');

  static bool get isArabic => locale.languageCode == 'ar';

  static bool get isEnglish => locale.languageCode == 'en';

  /// Arabic and Urdu are written right to left and use the Arabic names of
  /// surahs, reciters and Hijri months.
  static bool get isRtl => !isEnglish;

  static AppLocalizations get tr => lookupAppLocalizations(locale);
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

const _digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Formats a number with Arabic-Indic digits in Arabic and Western digits otherwise
/// (Urdu apps in Pakistan use Western digits).
String arNum(Object value) {
  if (!AppLang.isArabic) return value.toString();
  return value.toString().split('').map((c) {
    final d = int.tryParse(c);
    return d == null ? c : _digits[d];
  }).join();
}

/// Reads digits typed on an Arabic, Persian or Urdu keyboard as 0-9.
String westernDigits(String text) => text.replaceAllMapped(RegExp('[٠-٩۰-۹]'), (m) {
  final code = m[0]!.codeUnitAt(0);
  return '${code - (code >= 0x6F0 ? 0x6F0 : 0x660)}';
});

String twoDigits(int n) => arNum(n.toString().padLeft(2, '0'));

String formatTime(DateTime t) {
  final hour = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final suffix = t.hour < 12 ? AppLang.tr.timeAm : AppLang.tr.timePm;
  final time = '${arNum(hour)}:${twoDigits(t.minute)} $suffix';
  // Western digits after Urdu text would otherwise be laid out right to left
  // ("PM 5:44"); the mark keeps "5:44 PM" together.
  return AppLang.isRtl && !AppLang.isArabic ? '\u200E$time' : time;
}

String formatCountdown(Duration d) {
  if (d.isNegative) d = Duration.zero;
  const sep = '‎ : ‎';
  return '${twoDigits(d.inHours)}$sep${twoDigits(d.inMinutes % 60)}$sep${twoDigits(d.inSeconds % 60)}';
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whole calendar days, counted in UTC so that a clock change does not lose one.
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
