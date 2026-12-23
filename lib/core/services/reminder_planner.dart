import '../state/khatma_controller.dart';
import '../state/prayer_controller.dart';
import '../state/reminder_settings.dart';
import '../utils/arabic.dart';
import '../utils/hijri_date.dart';

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.type,
    required this.at,
    required this.title,
    required this.body,
    required this.payload,
    this.adhan = false,
  });

  final int id;
  final Reminder type;
  final DateTime at;
  final String title;
  final String body;
  final String payload;

  /// Plays the adhan instead of the default notification sound.
  final bool adhan;
}

/// iOS keeps at most 64 pending notifications per app.
const maxPlannedReminders = 60;

List<PlannedReminder> planReminders({
  required DateTime now,
  required ReminderSettings settings,
  required PrayerController prayer,
  required KhatmaController khatma,
  required int hijriOffset,
  int days = 10,
}) {
  if (!settings.enabled) return const [];
  final t = AppLang.tr;
  final result = <PlannedReminder>[];
  final today = dateOnly(now);

  for (var d = 0; d < days; d++) {
    final day = today.add(Duration(days: d));
    final ramadan = HijriDate.forDate(day, hijriOffset).isRamadan;
    final fajr = prayer.fajr(day);

    final adhanOn = settings.isOn(Reminder.adhan);
    final sound = settings.adhanSound;

    void add(
      Reminder type,
      DateTime at,
      String title,
      String body,
      String payload, {
      int slot = 0,
      bool adhan = false,
    }) {
      if (!settings.isOn(type) || !at.isAfter(now)) return;
      result.add(
        PlannedReminder(
          id: d * 20 + type.index + slot,
          type: type,
          at: at,
          title: title,
          body: body,
          payload: payload,
          adhan: adhan,
        ),
      );
    }

    // The iftar notification replaces the maghrib adhan on Ramadan days.
    final iftarReplacesMaghrib = ramadan && settings.isOn(Reminder.iftar);
    const maghribIndex = 3;

    if (adhanOn) {
      final times = prayer.timesFor(day).where((p) => p.prayer != Prayer.sunrise).toList();
      for (var i = 0; i < times.length; i++) {
        if (!settings.isAdhanOn(i) || (i == maghribIndex && iftarReplacesMaghrib)) continue;
        final p = times[i];
        add(Reminder.adhan, p.time, t.adhanTitle(p.name), t.adhanBody(p.name), 'prayer', slot: i, adhan: sound);
      }
    }

    if (ramadan) {
      add(
        Reminder.suhoor,
        fajr.subtract(Duration(minutes: settings.suhoorMinutes)),
        t.suhoorTitle,
        t.suhoorBody(arNum(settings.suhoorMinutes)),
        'fasting',
      );
      add(
        Reminder.iftar,
        prayer.maghrib(day),
        t.iftarTitle,
        t.iftarBody,
        'fasting',
        adhan: sound && adhanOn && settings.isAdhanOn(maghribIndex),
      );
    }

    // The night of the 21st is the evening before the 21st day.
    if (HijriDate.forDate(day.add(const Duration(days: 1)), hijriOffset).isLastTen) {
      final isha = prayer.timesFor(day).last.time;
      // Adhan slots take the ids right after its index, so this one sits past them.
      add(
        Reminder.lastTen,
        isha.add(const Duration(hours: 1)),
        t.lastTenTitle,
        t.lastTenNotifyBody,
        'lastTen',
        slot: 5,
      );
    }

    add(Reminder.morning, fajr.add(const Duration(minutes: 20)), t.morningTitle, t.morningBody, 'morning');
    add(Reminder.evening, prayer.asr(day).add(const Duration(minutes: 30)), t.eveningTitle, t.eveningBody, 'evening');

    final plan = khatma.plan;
    if (plan != null && !khatma.isFinished) {
      final index = day.difference(dateOnly(plan.startDate)).inDays;
      final inPlan = index >= 0 && index < plan.days;
      final doneToday = d == 0 && !khatma.notStartedYet && khatma.todayRatio >= 1;
      if (inPlan && !doneToday) {
        final body = d == 0 && !khatma.notStartedYet
            ? t.wirdBodyPages(arNum(khatma.todayFromPage), arNum(khatma.todayToPage))
            : t.wirdBodyGeneric;
        add(
          Reminder.wird,
          DateTime(day.year, day.month, day.day, settings.wirdTime.hour, settings.wirdTime.minute),
          t.wirdTitle,
          body,
          'mushaf',
        );
      }
    }
  }

  result.sort((a, b) => a.at.compareTo(b.at));
  return result.length > maxPlannedReminders ? result.sublist(0, maxPlannedReminders) : result;
}
