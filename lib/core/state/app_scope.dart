import 'package:flutter/widgets.dart';

import '../services/notification_service.dart';
import 'audio_download_manager.dart';
import 'dua_notebook_controller.dart';
import 'family_khatma_controller.dart';
import 'khatma_controller.dart';
import 'last_ten_controller.dart';
import 'prayer_controller.dart';
import 'recitation_controller.dart';
import 'reminder_settings.dart';
import 'settings_controller.dart';
import 'taraweeh_controller.dart';
import 'tasbeeh_controller.dart';

class AppScope extends InheritedWidget {
  const AppScope({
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
    required super.child,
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

  static AppScope of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()!;
  }

  static AppScope read(BuildContext context) {
    return context.getInheritedWidgetOfExactType<AppScope>()!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
