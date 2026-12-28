import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/data/mosque_link.dart';
import 'core/services/app_sync.dart';
import 'core/services/home_widget_service.dart';
import 'core/services/notification_service.dart';
import 'core/state/app_scope.dart';
import 'core/state/audio_download_manager.dart';
import 'core/state/dua_notebook_controller.dart';
import 'core/state/family_khatma_controller.dart';
import 'core/state/khatma_controller.dart';
import 'core/state/last_ten_controller.dart';
import 'core/state/prayer_controller.dart';
import 'core/state/recitation_controller.dart';
import 'core/state/reminder_settings.dart';
import 'core/state/settings_controller.dart';
import 'core/state/taraweeh_controller.dart';
import 'core/state/tasbeeh_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/arabic.dart';
import 'features/adhkar/data/adhkar_data.dart';
import 'features/adhkar/view/dhikr_list_view.dart';
import 'features/family/view/family_khatma_view.dart';
import 'features/mosque/view/mosque_view.dart';
import 'features/mushaf/view/mushaf_reader_view.dart';
import 'features/ramadan/view/last_ten_view.dart';
import 'features/shell/home_shell.dart';
import 'l10n/app_localizations.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [('Amiri Quran', 'amiriquran'), ('IBM Plex Sans Arabic', 'ibmplexsansarabic')]) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/OFL-$file.txt'));
    }
    yield LicenseEntryWithLineBreaks(
      [AppLang.isArabic ? 'صوت الأذان' : 'Adhan audio'],
      '${AppLang.isArabic ? 'الأذان بصوت عاقب عزيز (Aaqib Azeez)، من ويكيميديا كومنز' : 'Adhan recited by Aaqib Azeez, from Wikimedia Commons'}:\n'
      'https://commons.wikimedia.org/wiki/File:The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3\n\n'
      'Released into the public domain under CC0 1.0 Universal.',
    );
  });
  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsController(prefs);
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sadaqah.rafiq_ramadan.recitation',
    androidNotificationChannelName: AppLang.tr.channelRecitation,
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_stat_notify',
  );
  final downloads = AudioDownloadManager(prefs);
  await downloads.init();

  final khatma = KhatmaController(prefs);
  final family = FamilyKhatmaController(prefs);
  final prayer = PrayerController(prefs);
  final reminders = ReminderSettings(prefs);
  final notifications = NotificationService(onTap: (payload) => _openFromNotification(payload, settings, khatma));
  await notifications.init();
  final widget = HomeWidgetService();
  await widget.init();

  runApp(
    RafiqRamadanApp(
      settings: settings,
      khatma: khatma,
      family: family,
      prayer: prayer,
      recitation: RecitationController(prefs, downloads),
      downloads: downloads,
      reminders: reminders,
      notifications: notifications,
      tasbeeh: TasbeehController(prefs),
      lastTen: LastTenController(prefs),
      taraweeh: TaraweehController(prefs),
      duas: DuaNotebookController(prefs),
    ),
  );

  AppSync(
    settings: settings,
    khatma: khatma,
    prayer: prayer,
    reminders: reminders,
    notifications: notifications,
    widget: widget,
  ).start();

  // Family khatma and mosque links, including the one that launched the app.
  AppLinks().uriLinkStream.listen((uri) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;
      final link = uri.toString();
      if (MosqueLink.matches(link)) {
        openMosqueLink(navigator, reminders, link);
      } else {
        openFamilyLink(navigator, family, link);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  });

  final launch = await notifications.launchPayload();
  if (launch != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromNotification(launch, settings, khatma));
  }
}

void _openFromNotification(String payload, SettingsController settings, KhatmaController khatma) {
  final navigator = navigatorKey.currentState;
  if (navigator == null) return;
  if (payload == 'mushaf') {
    final page = khatma.isActive && !khatma.isFinished ? khatma.nextPage : settings.lastPage;
    navigator.push(MaterialPageRoute(builder: (_) => MushafReaderView(initialPage: page)));
    return;
  }
  if (payload == 'lastTen') {
    navigator.push(MaterialPageRoute(builder: (_) => const LastTenView()));
    return;
  }
  final category = adhkarCategories.where((c) => c.id == payload).firstOrNull;
  if (category != null) {
    navigator.push(MaterialPageRoute(builder: (_) => DhikrListView(category: category)));
  }
}

class RafiqRamadanApp extends StatelessWidget {
  const RafiqRamadanApp({
    super.key,
    required this.settings,
    required this.khatma,
    required this.family,
    required this.prayer,
    required this.recitation,
    required this.downloads,
    required this.reminders,
    required this.notifications,
    required this.tasbeeh,
    required this.lastTen,
    required this.taraweeh,
    required this.duas,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final FamilyKhatmaController family;
  final PrayerController prayer;
  final RecitationController recitation;
  final AudioDownloadManager downloads;
  final ReminderSettings reminders;
  final NotificationService notifications;
  final TasbeehController tasbeeh;
  final LastTenController lastTen;
  final TaraweehController taraweeh;
  final DuaNotebookController duas;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      khatma: khatma,
      family: family,
      prayer: prayer,
      recitation: recitation,
      downloads: downloads,
      reminders: reminders,
      notifications: notifications,
      tasbeeh: tasbeeh,
      lastTen: lastTen,
      taraweeh: taraweeh,
      duas: duas,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          navigatorKey: navigatorKey,
          onGenerateTitle: (context) => context.l10n.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const HomeShell(),
        ),
      ),
    );
  }
}
