import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../utils/arabic.dart';
import 'reminder_planner.dart';

class NotificationService {
  NotificationService({required this.onTap});

  final ValueChanged<String> onTap;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  NotificationDetails get _details => NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      AppLang.tr.channelReminders,
      channelDescription: AppLang.tr.channelRemindersDesc,
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  // Android fixes a channel's sound once it is created: rename the channel if adhan.mp3 changes.
  NotificationDetails get _adhanDetails => NotificationDetails(
    android: AndroidNotificationDetails(
      'adhan',
      AppLang.tr.channelAdhan,
      channelDescription: AppLang.tr.channelAdhanDesc,
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.reminder,
      sound: const RawResourceAndroidNotificationSound('adhan'),
    ),
    iOS: const DarwinNotificationDetails(sound: 'adhan.caf'),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tz_data.initializeTimeZones();
    try {
      final local = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(local.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_stat_notify'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final payload = r.payload;
        if (payload != null) onTap(payload);
      },
    );
  }

  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    return details!.notificationResponse?.payload;
  }

  Future<bool> requestPermission() async {
    if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
    if (Platform.isIOS) return await _ios?.requestPermissions(alert: true, sound: true, badge: false) ?? false;
    return false;
  }

  Future<bool> canScheduleExact() async {
    if (!Platform.isAndroid) return true;
    return await _android?.canScheduleExactNotifications() ?? false;
  }

  Future<void> requestExact() async {
    await _android?.requestExactAlarmsPermission();
  }

  Future<void> _applying = Future.value();
  int _latest = 0;

  /// Replaces everything scheduled. Calls run one after another, and one that a
  /// newer call has overtaken stops early.
  Future<void> apply(List<PlannedReminder> reminders) {
    final run = ++_latest;
    return _applying = _applying.catchError((_) {}).then((_) => _apply(reminders, run));
  }

  Future<void> _apply(List<PlannedReminder> reminders, int run) async {
    if (run != _latest) return;
    await _plugin.cancelAll();
    if (reminders.isEmpty) return;
    final exact = await canScheduleExact();
    final details = _details;
    final adhanDetails = _adhanDetails;
    for (final r in reminders) {
      if (run != _latest) return;
      await _plugin.zonedSchedule(
        id: r.id,
        title: r.title,
        body: r.body,
        payload: r.payload,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: r.adhan ? adhanDetails : details,
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
