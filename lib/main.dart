import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/state/app_scope.dart';
import 'core/state/khatma_controller.dart';
import 'core/state/prayer_controller.dart';
import 'core/state/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'features/shell/home_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(RafiqRamadanApp(
    settings: SettingsController(prefs),
    khatma: KhatmaController(prefs),
    prayer: PrayerController(prefs),
  ));
}

class RafiqRamadanApp extends StatelessWidget {
  const RafiqRamadanApp({
    super.key,
    required this.settings,
    required this.khatma,
    required this.prayer,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final PrayerController prayer;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      settings: settings,
      khatma: khatma,
      prayer: prayer,
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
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
