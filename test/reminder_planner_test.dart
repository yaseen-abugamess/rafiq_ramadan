import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/services/home_widget_service.dart';
import 'package:rafiq_ramadan/core/services/reminder_planner.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late ReminderSettings reminders;
  late PrayerController prayer;
  late KhatmaController khatma;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    reminders = ReminderSettings(prefs)..setEnabled(true);
    prayer = PrayerController(prefs);
    khatma = KhatmaController(prefs);
  });

  List<PlannedReminder> plan(DateTime now) => planReminders(
        now: now,
        settings: reminders,
        prayer: prayer,
        khatma: khatma,
        hijriOffset: 0,
      );

  test('nothing is planned while reminders are disabled', () {
    reminders.setEnabled(false);
    expect(plan(DateTime.now()), isEmpty);
  });

  test('ramadan days get suhoor and iftar, all in the future with unique ids', () {
    final start = dateOnly(HijriDate.nextRamadanStart(0));
    final now = start.add(const Duration(minutes: 1));
    final list = plan(now);

    expect(list.where((r) => r.type == Reminder.suhoor), isNotEmpty);
    expect(list.where((r) => r.type == Reminder.iftar).length, 10);
    expect(list.every((r) => r.at.isAfter(now)), isTrue);
    expect(list.map((r) => r.id).toSet().length, list.length);
    expect(list.length, lessThanOrEqualTo(64));

    final iftar = list.firstWhere((r) => r.type == Reminder.iftar);
    expect(iftar.at, prayer.maghrib(start));
    final suhoor = list.firstWhere((r) => r.type == Reminder.suhoor);
    expect(prayer.fajr(dateOnly(suhoor.at)).difference(suhoor.at), const Duration(minutes: 45));
  });

  test('no fasting reminders outside ramadan', () {
    final start = dateOnly(HijriDate.nextRamadanStart(0));
    final now = start.subtract(const Duration(days: 40));
    final list = plan(now);
    expect(list.where((r) => r.type == Reminder.suhoor || r.type == Reminder.iftar), isEmpty);
    expect(list.where((r) => r.type == Reminder.morning), isNotEmpty);
  });

  test('wird reminder respects plan and is skipped once today is done', () async {
    reminders.setWirdTime(const TimeOfDay(hour: 23, minute: 59));
    final today = dateOnly(DateTime.now());
    await khatma.start(KhatmaPlan(count: 1, days: 30, startDate: today));
    final now = today.add(const Duration(hours: 1));

    expect(plan(now).where((r) => r.type == Reminder.wird && r.at.day == today.day), isNotEmpty);

    khatma.markTodayDone();
    expect(plan(now).where((r) => r.type == Reminder.wird && r.at.day == today.day), isEmpty);
    expect(plan(now).where((r) => r.type == Reminder.wird), isNotEmpty);
  });

  test('widget events are upcoming and ordered', () {
    final now = DateTime.now();
    final events = widgetEvents(now: now, prayer: prayer, hijriOffset: 0);
    expect(events, isNotEmpty);
    expect(events.every((e) => e.at.isAfter(now)), isTrue);
    for (var i = 1; i < events.length; i++) {
      expect(events[i].at.isAfter(events[i - 1].at), isTrue);
    }
  });
}
