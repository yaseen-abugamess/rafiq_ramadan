import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/services/reminder_planner.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ReminderSettings settings;
  late PrayerController prayer;
  late KhatmaController khatma;
  // A Monday outside Ramadan.
  final monday = DateTime(2026, 12, 21, 0, 30);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settings = ReminderSettings(prefs)..setEnabled(true);
    prayer = PrayerController(prefs);
    khatma = KhatmaController(prefs);
  });

  List<PlannedReminder> plan(DateTime now, {int limit = maxPlannedReminders}) =>
      planReminders(now: now, settings: settings, prayer: prayer, khatma: khatma, hijriOffset: 0, limit: limit);

  List<PlannedReminder> on(List<PlannedReminder> l, DateTime day, Reminder type) =>
      l.where((r) => r.type == type && dateOnly(r.at) == dateOnly(day)).toList();

  List<DateTime> adhans(DateTime day) => [
    for (final p in prayer.timesFor(day))
      if (p.prayer != Prayer.sunrise) p.time,
  ];

  test('by default five minutes before the adhan and the iqama, maghrib iqama sooner', () {
    final list = plan(monday);
    final times = adhans(monday);
    expect(on(list, monday, Reminder.beforeAdhan).map((r) => r.at), [
      for (final a in times) a.subtract(const Duration(minutes: 5)),
    ]);
    expect(on(list, monday, Reminder.beforeIqama).map((r) => r.at), [
      for (var i = 0; i < 5; i++) times[i].add(Duration(minutes: i == 3 ? 5 : 15)),
    ]);
    expect(on(list, monday, Reminder.beforeAdhan).first.title, 'أذان الفجر بعد ٥ دقائق');
    expect(on(list, monday, Reminder.beforeIqama).first.title, 'إقامة صلاة الفجر بعد ٥ دقائق');
    expect(list.where((r) => r.type == Reminder.beforeAdhan).every((r) => !r.adhan), isTrue);
  });

  test('times can be changed, and each alert or prayer turned off', () {
    settings
      ..setMinutesBefore(Reminder.beforeAdhan, 12)
      ..setMinutesBefore(Reminder.beforeIqama, 2)
      ..setIqamaDelay(0, 30)
      ..toggleAdhan(4, false);
    var list = plan(monday);
    final fajr = adhans(monday).first;
    expect(on(list, monday, Reminder.beforeAdhan).first.at, fajr.subtract(const Duration(minutes: 12)));
    expect(on(list, monday, Reminder.beforeIqama).first.at, fajr.add(const Duration(minutes: 28)));
    expect(on(list, monday, Reminder.beforeIqama).length, 4);

    settings
      ..toggle(Reminder.beforeAdhan, false)
      ..toggle(Reminder.adhan, false);
    list = plan(monday);
    expect(on(list, monday, Reminder.beforeAdhan), isEmpty);
    expect(on(list, monday, Reminder.adhan), isEmpty);
    expect(on(list, monday, Reminder.beforeIqama).length, 4, reason: 'does not depend on the adhan alert');
  });

  test('no iqama alert at or before the adhan, nor for the friday prayer', () {
    settings
      ..setMinutesBefore(Reminder.beforeIqama, 10)
      ..setIqamaDelay(3, 10);
    expect(on(plan(monday), monday, Reminder.beforeIqama).length, 4);
    settings.setIqamaDelay(3, 15);
    final friday = DateTime(2026, 12, 25, 0, 30);
    final alerts = on(plan(friday), friday, Reminder.beforeIqama);
    expect(alerts.length, 4);
    final dhuhr = adhans(friday)[1];
    expect(alerts.any((r) => r.at.isAfter(dhuhr) && r.at.isBefore(dhuhr.add(const Duration(hours: 1)))), isFalse);
  });

  test('the friday adhan and its alert come at the time of the mosque, once', () {
    final friday = DateTime(2026, 12, 25, 0, 30);
    List<PlannedReminder> jumuah(Reminder type) =>
        on(plan(friday), friday, type).where((r) => r.title.contains('الجمعة')).toList();
    expect(jumuah(Reminder.adhan).single.at, adhans(friday)[1]);
    expect(on(plan(monday), monday, Reminder.adhan).any((r) => r.title.contains('الجمعة')), isFalse);

    settings.setFridayTime(const TimeOfDay(hour: 13, minute: 15));
    final mosque = DateTime(2026, 12, 25, 13, 15);
    expect(jumuah(Reminder.adhan).single.at, mosque);
    expect(jumuah(Reminder.adhan).single.title, 'أذان الجمعة');
    expect(jumuah(Reminder.beforeAdhan).single.at, mosque.subtract(const Duration(minutes: 5)));
    expect(on(plan(friday), friday, Reminder.adhan), hasLength(5));
    expect(on(plan(friday), friday, Reminder.beforeIqama), hasLength(4));
  });

  test('values stay within their limits', () {
    settings
      ..setMinutesBefore(Reminder.beforeAdhan, 0)
      ..setIqamaDelay(0, 99);
    expect(settings.minutesBefore(Reminder.beforeAdhan), 1);
    expect(settings.iqamaDelay(0), ReminderSettings.maxIqama);
  });

  test('on iOS the new alerts never push out the adhan', () {
    final ramadan = dateOnly(HijriDate.nextRamadanStart(0)).add(const Duration(days: 19, minutes: 1));
    for (final now in [monday, ramadan]) {
      final list = plan(now);
      expect(list.length, lessThanOrEqualTo(maxPlannedReminders));
      expect(list.map((r) => r.id).toSet().length, list.length);
      final extras = list.where((r) => r.type == Reminder.beforeAdhan || r.type == Reminder.beforeIqama);
      expect(extras.length, greaterThanOrEqualTo(18));
      for (var d = 0; d < 4; d++) {
        final day = DateTime(now.year, now.month, now.day + d);
        final calls = on(list, day, Reminder.adhan).length + on(list, day, Reminder.iftar).length;
        expect(calls, 5, reason: 'day $d from $now');
      }
      for (var i = 1; i < list.length; i++) {
        expect(list[i].at.isBefore(list[i - 1].at), isFalse);
      }
    }
  });

  test('android keeps every alert for the coming days', () {
    final list = plan(monday, limit: maxPlannedRemindersAndroid);
    expect(list.map((r) => r.id).toSet().length, list.length);
    for (var d = 0; d < 7; d++) {
      expect(on(list, monday.add(Duration(days: d)), Reminder.beforeAdhan).length, 5, reason: 'day $d');
    }
  });
}
