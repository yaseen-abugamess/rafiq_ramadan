import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/services/home_widget_service.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_stage.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ReminderSettings reminders;
  late PrayerController prayer;
  // A Monday outside Ramadan.
  final monday = DateTime(2026, 12, 21);

  Future<void> load([Map<String, Object> values = const {}]) async {
    SharedPreferences.setMockInitialValues(values);
    final prefs = await SharedPreferences.getInstance();
    reminders = ReminderSettings(prefs);
    prayer = PrayerController(prefs);
  }

  setUp(load);

  PrayerStage at(DateTime now) => prayerStages(now: now, prayer: prayer, reminders: reminders, hijriOffset: 0).first;

  DateTime adhan(DateTime day, Prayer p) => prayer.timesFor(day).firstWhere((x) => x.prayer == p).time;

  DateTime plus(DateTime t, int minutes) => t.add(Duration(minutes: minutes));

  test('stays on the prayer until 30 minutes after its iqama', () {
    final dhuhr = adhan(monday, Prayer.dhuhr);
    final asr = adhan(monday, Prayer.asr);

    final before = at(plus(dhuhr, -1));
    expect((before.kind, before.prayer, before.target), (StageKind.adhan, Prayer.dhuhr, dhuhr));

    final called = at(dhuhr);
    expect((called.kind, called.prayer, called.target), (StageKind.iqama, Prayer.dhuhr, plus(dhuhr, 20)));
    expect(called.label, 'متبقي على إقامة الظهر');

    for (final m in [20, 49]) {
      final praying = at(plus(dhuhr, m));
      expect((praying.kind, praying.prayer, praying.target), (StageKind.praying, Prayer.dhuhr, null));
      expect(praying.label, 'وقت صلاة الظهر');
      expect(praying.caption, startsWith('الإقامة'));
    }

    final after = at(plus(dhuhr, 50));
    expect((after.kind, after.prayer, after.target), (StageKind.adhan, Prayer.asr, asr));
  });

  test('follows the iqama time the user sets, with reminders off too', () {
    reminders.setIqamaDelay(1, 5);
    final dhuhr = adhan(monday, Prayer.dhuhr);
    expect(reminders.enabled, isFalse);
    expect(at(plus(dhuhr, 4)).target, plus(dhuhr, 5));
    expect(at(plus(dhuhr, 34)).kind, StageKind.praying);
    expect(at(plus(dhuhr, 35)).prayer, Prayer.asr);
  });

  test('friday prayer has no iqama countdown', () {
    final friday = DateTime(2026, 12, 25);
    final dhuhr = adhan(friday, Prayer.dhuhr);
    final stage = at(dhuhr);
    expect((stage.kind, stage.friday, stage.target), (StageKind.praying, true, null));
    expect(stage.label, 'وقت صلاة الجمعة');
    expect(stage.end, plus(dhuhr, 50));
    expect(at(adhan(friday, Prayer.asr)).kind, StageKind.iqama);
  });

  test('friday is called jumuah and follows the time of the mosque', () {
    final friday = DateTime(2026, 12, 25);
    final dhuhr = adhan(friday, Prayer.dhuhr);
    final asr = adhan(friday, Prayer.asr);
    expect(at(plus(dhuhr, -5)).label, 'الصلاة القادمة: الجمعة');
    expect(at(plus(adhan(monday, Prayer.dhuhr), -5)).label, 'الصلاة القادمة: الظهر');

    final mosque = DateTime(2026, 12, 25, 13, 15);
    expect(mosque.isAfter(dhuhr) && mosque.isBefore(asr), isTrue);
    reminders.setFridayTime(const TimeOfDay(hour: 13, minute: 15));
    final waiting = at(plus(dhuhr, 5));
    expect((waiting.kind, waiting.target, waiting.adhan), (StageKind.adhan, mosque, dhuhr));
    final praying = at(mosque);
    expect((praying.kind, praying.at, praying.end), (StageKind.praying, mosque, plus(mosque, 50)));
    expect(at(plus(adhan(monday, Prayer.dhuhr), 5)).kind, StageKind.iqama, reason: 'other days keep dhuhr');

    // Before dhuhr begins, or once asr has: the time of dhuhr.
    for (final wrong in [plus(dhuhr, -10), plus(asr, 5)]) {
      reminders.setFridayTime(TimeOfDay.fromDateTime(wrong));
      expect(at(plus(dhuhr, -5)).target, dhuhr);
    }
    reminders.setFridayTime(null);
    expect(at(plus(dhuhr, -5)).target, dhuhr);
  });

  test('never runs past sunrise or the next adhan', () {
    reminders
      ..setIqamaDelay(0, 60)
      ..setIqamaDelay(3, 60);
    final fajr = adhan(monday, Prayer.fajr);
    expect(at(plus(fajr, 61)).end.isAfter(adhan(monday, Prayer.sunrise)), isFalse);
    expect(at(adhan(monday, Prayer.sunrise)).prayer, Prayer.dhuhr);
    final isha = adhan(monday, Prayer.isha);
    expect(at(isha).prayer, Prayer.isha);
    expect(at(isha).kind, StageKind.iqama);
  });

  test('in ramadan goes back to iftar and imsak after each prayer', () {
    final day = HijriDate.nextRamadanStart(0).add(const Duration(days: 3));
    final next = DateTime(day.year, day.month, day.day + 1);
    final maghrib = adhan(day, Prayer.maghrib);
    final dhuhr = adhan(day, Prayer.dhuhr);
    final fajr = adhan(day, Prayer.fajr);

    expect((at(plus(fajr, -10)).kind, at(plus(fajr, -10)).target), (StageKind.imsak, fajr));
    expect(at(fajr).kind, StageKind.iqama);
    expect((at(plus(dhuhr, -10)).kind, at(plus(dhuhr, -10)).target), (StageKind.iftar, maghrib));
    expect(at(plus(dhuhr, 5)).kind, day.weekday == DateTime.friday ? StageKind.praying : StageKind.iqama);
    expect((at(plus(dhuhr, 51)).kind, at(plus(dhuhr, 51)).target), (StageKind.iftar, maghrib));
    expect((at(maghrib).kind, at(maghrib).target), (StageKind.iqama, plus(maghrib, 10)));
    expect((at(plus(maghrib, 41)).kind, at(plus(maghrib, 41)).target), (StageKind.imsak, adhan(next, Prayer.fajr)));
  });

  test('stages follow each other without gaps, also across midnight far north', () async {
    // Oslo in May: isha comes close to midnight.
    await load({'p.lat': 59.91, 'p.lng': 10.75});
    for (final start in [monday, DateTime(2026, 5, 10), DateTime(2027, 2, 6)]) {
      for (var h = 0; h < 48; h++) {
        final now = start.add(Duration(hours: h, minutes: 7));
        final list = prayerStages(now: now, prayer: prayer, reminders: reminders, hijriOffset: 0, days: 3).toList();
        expect(list, isNotEmpty);
        var last = now;
        for (final s in list) {
          expect(s.end.isAfter(last), isTrue, reason: '$now: ${s.kind} ${s.prayer}');
          expect(s.target?.isBefore(s.end) ?? false, isFalse, reason: '$now: ${s.kind} ${s.prayer}');
          last = s.end;
        }
      }
    }
  });

  test('the widget gets the same stages, with 0 for no countdown', () {
    final dhuhr = adhan(monday, Prayer.dhuhr);
    final events = widgetEvents(now: plus(dhuhr, 1), prayer: prayer, reminders: reminders, hijriOffset: 0);
    expect(events[0].toJson()['d'], plus(dhuhr, 20).millisecondsSinceEpoch);
    expect(events[1].toJson()['d'], 0);
    expect(events[1].toJson()['t'], plus(dhuhr, 50).millisecondsSinceEpoch);
    expect(events[2].toJson()['d'], adhan(monday, Prayer.asr).millisecondsSinceEpoch);
  });
}
