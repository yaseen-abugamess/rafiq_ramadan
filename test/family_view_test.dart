import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_meanings.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/dua_notebook_controller.dart';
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
import 'package:rafiq_ramadan/features/duas/view/dua_notebook_view.dart';
import 'package:rafiq_ramadan/features/family/view/family_khatma_view.dart';
import 'package:rafiq_ramadan/features/khatma/view/completion_card.dart';
import 'package:rafiq_ramadan/features/khatma/view/khatma_view.dart';
import 'package:rafiq_ramadan/features/khatma/view/plan_adjustment_card.dart';
import 'package:rafiq_ramadan/features/mosque/view/mosque_view.dart';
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
      final list = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(find.text(AppLang.tr.fridayTime), 200, scrollable: list);
      for (final time in const [TimeOfDay(hour: 13, minute: 15), TimeOfDay(hour: 3, minute: 0)]) {
        reminders.setFridayTime(time);
        await tester.pump();
        await tester.ensureVisible(find.byIcon(Icons.close));
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      expect(reminders.fridayTime, isNull);
      await tester.ensureVisible(find.text(AppLang.tr.fridayTime));
      await tester.pump();
      await tester.tap(find.text(AppLang.tr.fridayTime));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(
        find.text(MaterialLocalizations.of(tester.element(find.byType(TimePickerDialog))).okButtonLabel),
      );
      await tester.pumpAndSettle();
      expect(reminders.fridayTime, isNotNull);
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -350));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      await show(const MosqueView());
      for (var i = 0; i < 4; i++) {
        await tester.drag(find.byType(ListView), const Offset(0, -350));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      final duas = DuaNotebookController(
        prefs,
      )..add(const OwnDua(text: 'اللهم اشف أمي وارحم أبي وأصلح أولادي وبارك لنا فيما رزقتنا', person: 'والدي ووالدتي'));
      expect(duas.duas, hasLength(1));
      await show(const DuaNotebookView());
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'دعاء جديد');
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text(AppLang.tr.mosqueSave));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));
      await tester.tap(find.byIcon(Icons.delete_outline).first);
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
      await tester.tap(find.text(AppLang.tr.undo));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.delete_outline), findsNWidgets(2));
      await show(
        const Scaffold(
          body: SingleChildScrollView(child: DuaMomentCard(moment: DuaMoment.lastThird)),
        ),
      );

      // Ten days missed out of thirty, then a plan whose days are over.
      for (final (count, ago) in [(3, 10), (1, 45)]) {
        await khatma.start(
          KhatmaPlan(
            count: count,
            days: 30,
            startDate: dateOnly(DateTime.now().subtract(Duration(days: ago))),
          ),
        );
        await show(
          Scaffold(
            body: SingleChildScrollView(
              child: PlanAdjustmentCard(khatma: khatma, padding: EdgeInsets.zero),
            ),
          ),
        );
        expect(find.byType(OutlinedButton), count == 3 ? findsNWidgets(3) : findsOneWidget);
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
