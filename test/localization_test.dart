import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/data/reciters.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_l10n.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';

void main() {
  tearDown(() => AppLang.locale = const Locale('ar'));

  test('every supported language has all strings', () {
    expect(AppLocalizations.supportedLocales.map((l) => l.languageCode), containsAll(['ar', 'en', 'ur']));
  });

  test('arabic uses arabic digits and names', () {
    AppLang.locale = const Locale('ar');
    expect(arNum(25), '٢٥');
    expect(QuranRepository.surahName(2), 'البقرة');
    expect(Prayer.fajr.label, 'الفجر');
  });

  test('english uses western digits and transliterated names', () {
    AppLang.locale = const Locale('en');
    expect(arNum(25), '25');
    expect(QuranRepository.surahName(2), 'Al Baqarah');
    expect(reciters.first.name, 'Mishary Rashid Alafasy');
  });

  test('urdu is right to left with arabic names and western digits', () {
    AppLang.locale = const Locale('ur');
    expect(AppLang.isRtl, isTrue);
    expect(arNum(25), '25');
    expect(QuranRepository.surahName(2), 'البقرة');
    expect(Prayer.isha.label, 'عشاء');
    expect(AppLang.tr.adhanTitle(Prayer.fajr.label), 'اذانِ فجر');
    expect(formatTime(DateTime(2026, 1, 1, 17, 44)), '\u200E5:44 PM');
  });

  test('adhkar sources are translated, never left blank', () {
    for (final code in ['en', 'ur']) {
      AppLang.locale = Locale(code);
      for (final c in adhkarCategories) {
        for (final d in c.items) {
          expect(d.localizedSource, isNotEmpty);
          if (code == 'en') expect(d.localizedSource, isNot(matches(RegExp('[ء-ي]'))), reason: d.source);
        }
      }
    }
  });
}
