import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/services/app_sync.dart';
import 'core/services/home_widget_service.dart';
import 'core/services/notification_service.dart';
import 'core/state/app_scope.dart';
import 'core/state/audio_download_manager.dart';
import 'core/state/khatma_controller.dart';
import 'core/state/prayer_controller.dart';
import 'core/state/recitation_controller.dart';
import 'core/state/reminder_settings.dart';
import 'core/state/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/adhkar/data/adhkar_data.dart';
import 'features/adhkar/view/dhikr_list_view.dart';
import 'features/mushaf/view/mushaf_reader_view.dart';
import 'features/shell/home_shell.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in [('Amiri Quran', 'amiriquran'), ('IBM Plex Sans Arabic', 'ibmplexsansarabic')]) {
      yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/OFL-$file.txt'));
    }
  });
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.sadaqah.rafiq_ramadan.recitation',
    androidNotificationChannelName: 'التلاوة',
    androidNotificationOngoing: true,
    androidNotificationIcon: 'drawable/ic_stat_notify',
  );
  final prefs = await SharedPreferences.getInstance();
  final downloads = AudioDownloadManager(prefs);
  await downloads.init();

  final settings = SettingsController(prefs);
  final khatma = KhatmaController(prefs);
  final prayer = PrayerController(prefs);
  final reminders = ReminderSettings(prefs);
  final notifications = NotificationService(
    onTap: (payload) => _openFromNotification(payload, settings, khatma),
  );
  await notifications.init();
  final widget = HomeWidgetService();
  await widget.init();

  runApp(RafiqRamadanApp(
    settings: settings,
    khatma: khatma,
    prayer: prayer,
    recitation: RecitationController(prefs, downloads),
    downloads: downloads,
    reminders: reminders,
    notifications: notifications,
  ));

  AppSync(
    settings: settings,
    khatma: khatma,
    prayer: prayer,
    reminders: reminders,
    notifications: notifications,
    widget: widget,
  ).start();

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
    required this.prayer,
    required this.recitation,
    required this.downloads,
    required this.reminders,
    required this.notifications,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final PrayerController prayer;
  final RecitationController recitation;
  final AudioDownloadManager downloads;
  final ReminderSettings reminders;
  final NotificationService notifications;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      khatma: khatma,
      prayer: prayer,
      recitation: recitation,
      downloads: downloads,
      reminders: reminders,
      notifications: notifications,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          navigatorKey: navigatorKey,
          title: 'رفيق رمضان',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: settings.themeMode,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const HomeShell(),
        ),
      ),
    );
  }
}
