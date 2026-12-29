import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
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
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/view/dhikr_list_view.dart';
import 'package:rafiq_ramadan/features/adhkar/view/tasbeeh_view.dart';
import 'package:rafiq_ramadan/features/downloads/view/downloads_view.dart';
import 'package:rafiq_ramadan/features/duas/view/dua_notebook_view.dart';
import 'package:rafiq_ramadan/features/duas/view/share_dua_view.dart';
import 'package:rafiq_ramadan/features/family/view/family_khatma_view.dart';
import 'package:rafiq_ramadan/features/mosque/view/mosque_view.dart';
import 'package:rafiq_ramadan/features/mushaf/view/mushaf_reader_view.dart';
import 'package:rafiq_ramadan/features/mushaf/view/recitation_widgets.dart';
import 'package:rafiq_ramadan/features/ramadan/view/last_ten_view.dart';
import 'package:rafiq_ramadan/features/reminders/view/reminders_view.dart';
import 'package:rafiq_ramadan/features/shell/home_shell.dart';
import 'package:rafiq_ramadan/features/today/view/settings_sheet.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Android draws its navigation bar over the app: the end of every page must
/// come to rest above it.
void main() {
  const height = 700.0;
  const bar = 48.0;

  testWidgets('nothing stays behind the navigation bar', (tester) async {
    tester.view.physicalSize = const Size(360, height);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 24, bottom: bar);
    tester.view.viewPadding = const FakeViewPadding(top: 24, bottom: bar);
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final font = FontLoader('IBMPlexSansArabic')
        ..addFont(File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
      await font.load();
    });
    SharedPreferences.setMockInitialValues({'language': 'ar', 'p.lat': 21.42, 'p.lng': 39.82});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsController(prefs);
    final downloads = AudioDownloadManager(prefs);
    final recitation = RecitationController(prefs, downloads);
    final family = FamilyKhatmaController(prefs);
    final khatma = family.create('');

    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<void> show(Widget home) async {
      await tester.pumpWidget(
        AppScope(
          settings: settings,
          khatma: KhatmaController(prefs),
          family: family,
          prayer: PrayerController(prefs),
          recitation: recitation,
          downloads: downloads,
          reminders: ReminderSettings(prefs),
          notifications: NotificationService(onTap: (_) {}),
          tasbeeh: TasbeehController(prefs),
          lastTen: LastTenController(prefs),
          taraweeh: TaraweehController(prefs),
          duas: DuaNotebookController(prefs),
          child: MaterialApp(
            key: UniqueKey(),
            theme: ThemeData(fontFamily: 'IBMPlexSansArabic', platform: TargetPlatform.android),
            locale: const Locale('ar'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: home,
          ),
        ),
      );
      await settle();
    }

    /// Scrolls every upright list on screen to its end, then looks for the
    /// lowest text, icon or switch.
    Future<void> expectClear(String page) async {
      for (final element in find.byType(Scrollable).hitTestable().evaluate().toList()) {
        if (!element.mounted) continue;
        final position = ((element as StatefulElement).state as ScrollableState).position;
        if (position.axis != Axis.vertical) continue;
        for (var i = 0; i < 200 && position.extentAfter > 0; i++) {
          position.jumpTo(position.maxScrollExtent);
          await tester.pump();
        }
      }
      await settle();
      final seen = find.byWidgetPredicate((w) => w is RichText || w is Switch).hitTestable();
      expect(seen, findsWidgets, reason: page);
      for (final e in seen.evaluate()) {
        final box = e.renderObject! as RenderBox;
        final bottom = box.localToGlobal(Offset(0, box.size.height)).dy;
        final w = e.widget;
        expect(bottom, lessThanOrEqualTo(height - bar), reason: '$page: ${w is RichText ? w.text.toPlainText() : w}');
      }
      expect(tester.takeException(), isNull, reason: page);
    }

    for (var tab = 0; tab < 4; tab++) {
      await show(HomeShell(initialIndex: tab));
      await expectClear('tab $tab');
    }
    final pages = <String, Widget>{
      'adhkar': DhikrListView(category: adhkarCategories.first),
      'all duas': DhikrListView(category: allDuas),
      'tasbeeh': const TasbeehView(),
      'downloads': const DownloadsView(),
      'notebook': const DuaNotebookView(),
      'share dua': ShareDuaView(text: allDuas.items.first.text, source: allDuas.items.first.source),
      'family list': const FamilyKhatmaListView(),
      'family': FamilyKhatmaDetailView(id: khatma.id),
      'mosque': const MosqueView(),
      'last ten': const LastTenView(),
      'reminders': const RemindersView(),
      'mushaf': const MushafReaderView(initialPage: 50),
    };
    for (final MapEntry(key: name, value: page) in pages.entries) {
      await show(page);
      await expectClear(name);
    }

    await tester.tap(find.byTooltip(AppLang.tr.readingSettings));
    await settle();
    await expectClear('reading settings');

    final sheets = <String, void Function(BuildContext)>{
      'settings': showSettingsSheet,
      'reciters': (context) => showReciterPicker(context, recitation),
    };
    for (final MapEntry(key: name, value: open) in sheets.entries) {
      await show(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(onPressed: () => open(context), child: const Text('open')),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await settle();
      await expectClear(name);
    }
  });
}
