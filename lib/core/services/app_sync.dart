import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';

import '../state/khatma_controller.dart';
import '../state/prayer_controller.dart';
import '../state/reminder_settings.dart';
import '../state/settings_controller.dart';
import 'home_widget_service.dart';
import 'notification_service.dart';
import 'reminder_planner.dart';

class AppSync with WidgetsBindingObserver {
  AppSync({
    required this.settings,
    required this.khatma,
    required this.prayer,
    required this.reminders,
    required this.notifications,
    required this.widget,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final PrayerController prayer;
  final ReminderSettings reminders;
  final NotificationService notifications;
  final HomeWidgetService widget;

  Timer? _debounce;

  void start() {
    WidgetsBinding.instance.addObserver(this);
    for (final l in [settings, khatma, prayer, reminders]) {
      l.addListener(_schedule);
    }
    sync();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => settings.systemLocalesChanged();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) sync();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 800), sync);
  }

  Future<void> sync() async {
    reminders.setExactAllowed(await notifications.canScheduleExact());
    await notifications.apply(planReminders(
      now: DateTime.now(),
      settings: reminders,
      prayer: prayer,
      khatma: khatma,
      hijriOffset: settings.hijriOffset,
      limit: Platform.isAndroid ? maxPlannedRemindersAndroid : maxPlannedReminders,
    ));
    await widget.update(prayer: prayer, reminders: reminders, khatma: khatma, hijriOffset: settings.hijriOffset);
  }
}
