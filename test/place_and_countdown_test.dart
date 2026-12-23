import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/city_finder.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/wird_listening.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/today/view/ramadan_countdown_card.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  tearDown(() => AppLang.locale = const Locale('ar'));

  group('place', () {
    final finder = CityFinder.parse(File('assets/data/cities.txt').readAsStringSync());

    test('names the city the user is in', () {
      AppLang.locale = const Locale('ar');
      String at(double lat, double lng) => finder.find(lat, lng)!.name;
      expect(at(21.4225, 39.8262), 'مكة المكرمة');
      expect(at(24.468, 39.611), 'المدينة المنورة');
      expect(at(31.95, 35.93), 'عمّان');
      expect(at(32.07, 36.09), 'الزرقاء');
      expect(at(31.778, 35.235), 'القدس');
      expect(at(31.5, 34.466), 'غزة');
      expect(at(25.35, 55.39), 'الشارقة');
      expect(at(30.044, 31.236), 'القاهرة');
      expect(at(51.5, -0.12), 'لندن');
      expect(at(40.71, -74.0), 'نيويورك');
      expect(finder.find(31.95, 35.93)!.near, isFalse);
      AppLang.locale = const Locale('ur');
      expect(at(24.86, 67.01), 'کراچی');
      AppLang.locale = const Locale('en');
      expect(at(21.4225, 39.8262), 'Makkah');
    });

    test('says near outside a city and nothing far from all', () {
      expect(finder.find(31.6, 36.3)?.near ?? true, isTrue);
      expect(finder.find(0, -30), isNull);
    });

    test('every line is complete', () {
      for (final line in File('assets/data/cities.txt').readAsLinesSync()) {
        final f = line.split('|');
        expect(f.length, 6, reason: line);
        expect(double.parse(f[0]).abs() <= 90 && double.parse(f[1]).abs() <= 180 && int.parse(f[2]) > 0, isTrue);
        expect(f[3], isNotEmpty, reason: line);
      }
    });

    testWidgets('without a location the times are for Makkah', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prayer = PrayerController(await SharedPreferences.getInstance());
      expect(prayer.placeName, contains('مكة المكرمة'));
    });

    testWidgets('a saved location is named after a restart', (tester) async {
      SharedPreferences.setMockInitialValues({'p.lat': 31.95, 'p.lng': 35.93});
      final prefs = await SharedPreferences.getInstance();
      late PrayerController prayer;
      await tester.runAsync(() async {
        prayer = PrayerController(prefs);
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      expect(prayer.placeName, 'عمّان');
    });
  });

  test('digits from arabic and urdu keyboards are read', () {
    expect(westernDigits('٤٥'), '45');
    expect(westernDigits('۱۲0'), '120');
  });

  test('more than one khatma a day is described by its page count', () async {
    SharedPreferences.setMockInitialValues({});
    final khatma = KhatmaController(await SharedPreferences.getInstance());
    AppLang.locale = const Locale('en');
    String text() => khatma.wirdPages(AppLang.tr, AppLang.tr.pageRange);
    await khatma.start(KhatmaPlan(count: 45, days: 30, startDate: dateOnly(DateTime.now())));
    expect(text(), '906 pages, starting at page 1');
    final wird = WirdListening(khatma);
    expect(wird.isLast(wird.end), isFalse, reason: 'page 302 comes round twice today');
    for (var p = 1; p <= 302; p++) {
      khatma.onPageRead(p);
    }
    expect(wird.isLast(wird.end), isTrue);
    await khatma.start(KhatmaPlan(count: 30, days: 30, startDate: dateOnly(DateTime.now())));
    expect(text(), 'Pages 1 to 604');
  });

  for (final lang in ['ar', 'en', 'ur']) {
    testWidgets('countdown fits a small phone with large text in $lang', (tester) async {
      await tester.runAsync(() async {
        final font = FontLoader(
          'IBMPlexSansArabic',
        )..addFont(File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
        await font.load();
      });
      AppLang.locale = Locale(lang);
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final days in [0, 1, 2, 3, 47, 354]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(fontFamily: 'IBMPlexSansArabic'),
            locale: Locale(lang),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: ListView(
              padding: const EdgeInsets.all(16),
              children: [RamadanCountdownCard(days: days, start: DateTime(2027, 2, 8), year: 1448, hijriDay: 14)],
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: '$days');
        if (lang == 'ar' && days == 2) expect(find.text('يومان'), findsOneWidget);
        if (lang == 'ar' && days == 47) expect(find.text('يومًا'), findsOneWidget);
      }
    });
  }
}
