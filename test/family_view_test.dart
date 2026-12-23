import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_meanings.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/family_khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/last_ten_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/recitation_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/settings_controller.dart';
import 'package:rafiq_ramadan/core/state/taraweeh_controller.dart';
import 'package:rafiq_ramadan/core/state/tasbeeh_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/family/view/family_khatma_view.dart';
import 'package:rafiq_ramadan/features/khatma/view/completion_card.dart';
import 'package:rafiq_ramadan/features/khatma/view/khatma_view.dart';
import 'package:rafiq_ramadan/features/ramadan/view/last_ten_view.dart';
import 'package:rafiq_ramadan/features/ramadan/view/taraweeh_view.dart';
import 'package:rafiq_ramadan/features/reminders/view/reminders_view.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeMeanings extends QuranMeanings {
  @override
  Future<Map<int, SurahMeanings>> load(MeaningEdition edition, Iterable<int> surahs) async => {
    for (final s in surahs)
      s: SurahMeanings('1.0.1', {
        for (var v = 1; v <= 40; v++)
          v: const VerseMeaning('شرح الكلمة في الآية بنص طويل يلتف على أكثر من سطر', '[1] حاشية'),
      }),
  };
}

/// Small phone, large text, every language: nothing may overflow or throw.
void main() {
  setUpAll(() async {
    final font = FontLoader('IBMPlexSansArabic')
      ..addFont(File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
    await font.load();
  });

  for (final lang in ['ar', 'en', 'ur']) {
    testWidgets('family khatma, card and wird screens fit in $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      SharedPreferences.setMockInitialValues({'language': lang});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsController(prefs);
      final khatma = KhatmaController(prefs);
      await khatma.start(KhatmaPlan(count: 1, days: 30, startDate: dateOnly(DateTime.now())));
      final family = FamilyKhatmaController(prefs);
      final shared = family.create('والدي رحمه الله وأموات المسلمين');
      family.assign(shared, {1, 2, 3}, 'عبد الرحمن بن عبد الله');
      family.setDone(shared, 1, true);
      final downloads = AudioDownloadManager(prefs);
      final reminders = ReminderSettings(prefs);

      Future<void> show(Widget home) async {
        await tester.pumpWidget(
          AppScope(
            settings: settings,
            khatma: khatma,
            family: family,
            prayer: PrayerController(prefs),
            recitation: RecitationController(prefs, downloads),
            downloads: downloads,
            reminders: reminders,
            notifications: NotificationService(onTap: (_) {}),
            tasbeeh: TasbeehController(prefs),
            lastTen: LastTenController(prefs),
            taraweeh: TaraweehController(prefs, meanings: _FakeMeanings()),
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
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      await show(const KhatmaView());
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();
      expect(find.byIcon(Icons.headphones), findsOneWidget);
      expect(tester.takeException(), isNull);
      await khatma.reset();
      await show(const KhatmaView());
      await tester.tap(find.text(AppLang.tr.khatmaCountOther));
      await tester.pump();
      FilledButton start() => tester.widget(find.byType(FilledButton, skipOffstage: false));
      Future<void> type(String text) async {
        await tester.enterText(find.byType(TextField).first, text);
        await tester.pump();
        await tester.scrollUntilVisible(find.byType(FilledButton), 200, scrollable: find.byType(Scrollable).first);
        expect(tester.takeException(), isNull);
      }

      await type('١١');
      expect(start().onPressed, isNull);
      await tester.scrollUntilVisible(
        find.text(AppLang.tr.khatmaCountMax(arNum(10))),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await type('١٠');
      start().onPressed!();
      await tester.pump();
      expect(khatma.plan!.count, 10);
      await show(const FamilyKhatmaListView());
      await show(CompletionCardView(dedication: 'والدي رحمه الله وأموات المسلمين أجمعين', family: true));
      await show(FamilyKhatmaDetailView(id: shared.id));
      await tester.drag(find.byType(ListView), const Offset(0, -900));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.qr_code_2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byIcon(Icons.send_outlined), findsOneWidget);

      reminders.setEnabled(true);
      await show(const RemindersView());
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -350));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      await show(const LastTenView());
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pump();
      expect(tester.takeException(), isNull);

      await show(const TaraweehView(year: 1448, night: 30));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -500));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('شرح الكلمة'), findsWidgets);
    });
  }
}
