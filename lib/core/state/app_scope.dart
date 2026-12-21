import 'package:flutter/widgets.dart';

import 'khatma_controller.dart';
import 'prayer_controller.dart';
import 'settings_controller.dart';

class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.settings,
    required this.khatma,
    required this.prayer,
    required super.child,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final PrayerController prayer;

  static AppScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
