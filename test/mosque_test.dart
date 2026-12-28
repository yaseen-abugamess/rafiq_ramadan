import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/mosque_link.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/dua_notebook_controller.dart';
import 'package:rafiq_ramadan/core/state/family_khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/last_ten_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_stage.dart';
import 'package:rafiq_ramadan/core/state/recitation_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/settings_controller.dart';
import 'package:rafiq_ramadan/core/state/taraweeh_controller.dart';
import 'package:rafiq_ramadan/core/state/tasbeeh_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:rafiq_ramadan/features/mosque/view/mosque_screen_view.dart';
import 'package:rafiq_ramadan/features/mosque/view/mosque_view.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _url(Object data) => '${MosqueLink.page}#${base64Url.encode(utf8.encode(jsonEncode(data))).replaceAll('=', '')}';

void main() {
  setUpAll(() async {
    final font = FontLoader('IBMPlexSansArabic')
      ..addFont(File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
    await font.load();
  });

  Future<SharedPreferences> prefsWith(Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    return SharedPreferences.getInstance();
  }

  test('a link carries the times of one phone to another', () async {
    final mine = ReminderSettings(await prefsWith({}))
      ..setMosqueName('  مسجد   النور ')
      ..setIqamaDelay(0, 25)
      ..setIqamaDelay(3, 5)
      ..setFridayTime(const TimeOfDay(hour: 13, minute: 15));
    final message = 'أوقات المسجد\n${mine.mosque.url}\n';
    final app = 'rafiqramadan://mosque#${mine.mosque.payload}';

    final theirs = ReminderSettings(await prefsWith({}));
    for (final text in [message, app]) {
      theirs.applyMosque(MosqueLink.parse(text)!);
      expect(theirs.mosqueName, 'مسجد النور');
      expect([for (var i = 0; i < 5; i++) theirs.iqamaDelay(i)], [25, 20, 20, 5, 20]);
      expect(theirs.fridayTime, const TimeOfDay(hour: 13, minute: 15));
    }

    mine.setFridayTime(null);
    theirs.applyMosque(MosqueLink.parse(mine.mosque.url)!);
    expect(theirs.fridayTime, isNull);
  });

  test('rejects links that are broken or out of range', () {
    final good = {
      'v': 1,
      'i': [20, 20, 20, 10, 20],
      'f': 800,
    };
    expect(MosqueLink.parse(_url(good)), isNotNull);
    for (final bad in [
      {...good, 'v': 2},
      {
        ...good,
        'i': [20, 20, 20, 10],
      },
      {
        ...good,
        'i': [20, 20, 20, 10, 61],
      },
      {
        ...good,
        'i': [0, 20, 20, 10, 20],
      },
      {
        ...good,
        'i': [20, 20, '20', 10, 20],
      },
      {...good, 'f': 1440},
      {...good, 'f': 'x'},
      {...good, 'n': 5},
      [1, 2, 3, 4, 5, 6, 7, 8, 9],
    ]) {
      expect(MosqueLink.parse(_url(bad)), isNull, reason: '$bad');
    }
    expect(MosqueLink.parse('https://example.com/#abc'), isNull);
    expect(MosqueLink.matches('rafiqramadan://family#abc'), isFalse);
  });

  test('the mosque screen counts down to prayers on a fasting day', () async {
    final prefs = await prefsWith({});
    final prayer = PrayerController(prefs);
    final reminders = ReminderSettings(prefs);
    var day = HijriDate.nextRamadanStart(0).add(const Duration(days: 3));
    while (day.weekday == DateTime.friday) {
      day = day.add(const Duration(days: 1));
    }
    final dhuhr = prayer.timesFor(day)[2].time;
    PrayerStage stage(bool only) => prayerStages(
      now: dhuhr.subtract(const Duration(hours: 1)),
      prayer: prayer,
      reminders: reminders,
      hijriOffset: 0,
      prayersOnly: only,
    ).first;
    expect(stage(false).kind, StageKind.iftar);
    expect((stage(true).kind, stage(true).target), (StageKind.adhan, dhuhr));
  });

  for (final lang in ['ar', 'en', 'ur']) {
    for (final size in const [Size(320, 568), Size(568, 320), Size(1280, 800), Size(1920, 1080), Size(800, 1280)]) {
      testWidgets('the mosque screen fits ${size.width.toInt()}x${size.height.toInt()} in $lang', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final prefs = await prefsWith({
          'language': lang,
          'n.mosqueName': 'مسجد عبد الرحمن بن عوف الكبير',
          'n.fridayTime': 795,
        });
        final downloads = AudioDownloadManager(prefs);
        final reminders = ReminderSettings(prefs);
        Future<void> show(Widget home) => tester.pumpWidget(
          AppScope(
            settings: SettingsController(prefs),
            khatma: KhatmaController(prefs),
            family: FamilyKhatmaController(prefs),
            prayer: PrayerController(prefs),
            recitation: RecitationController(prefs, downloads),
            downloads: downloads,
            reminders: reminders,
            notifications: NotificationService(onTap: (_) {}),
            tasbeeh: TasbeehController(prefs),
            lastTen: LastTenController(prefs),
            taraweeh: TaraweehController(prefs),
            duas: DuaNotebookController(prefs),
            child: MaterialApp(
              key: UniqueKey(),
              theme: ThemeData(fontFamily: 'IBMPlexSansArabic'),
              locale: Locale(lang),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: home,
            ),
          ),
        );
        await show(const MosqueScreenView());
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(find.byIcon(Icons.close), findsOneWidget);
        // Sunrise has no adhan, and the clock fills its place.
        final wide = size.width > size.height;
        expect(find.text('${AppLang.tr.mosqueAdhan} '), wide ? findsNothing : findsNWidgets(5));
        final clock = tester.getRect(
          find.text(formatTime(DateTime.now()).replaceAll('\u200E', '').split(' ').first).first,
        );
        expect(clock.height, greaterThan(size.height * (wide ? 0.25 : 0.12)));
        await tester.pump(const Duration(seconds: 6));
        expect(find.byIcon(Icons.close), findsNothing);
        await tester.tapAt(size.center(Offset.zero));
        await tester.pump();
        expect(find.byIcon(Icons.close), findsOneWidget);

        // A link changes nothing until it is accepted.
        late NavigatorState navigator;
        await show(
          Scaffold(
            body: Builder(
              builder: (context) {
                navigator = Navigator.of(context);
                return const SizedBox();
              },
            ),
          ),
        );
        const link = MosqueLink(name: 'مسجد النور', iqama: [30, 15, 15, 5, 15]);
        openMosqueLink(navigator, reminders, link.url);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.text(AppLang.tr.dialogCancel));
        await tester.pumpAndSettle();
        expect(reminders.iqamaDelay(0), 20);
        openMosqueLink(navigator, reminders, link.url);
        await tester.pumpAndSettle();
        await tester.tap(find.text(AppLang.tr.mosqueApply));
        await tester.pumpAndSettle();
        expect(reminders.iqamaDelay(0), 30);
        expect(reminders.mosqueName, 'مسجد النور');
      });
    }
  }
}
