import '../state/khatma_controller.dart';
import '../state/prayer_controller.dart';
import '../state/prayer_stage.dart';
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

/// Android has no such limit; this only keeps scheduling quick.
const maxPlannedRemindersAndroid = 180;

/// Where room is short, the alerts before adhan and iqama are planned only this
/// far ahead, so that they never push out the adhan itself.
const _extrasWindow = Duration(hours: 48);

const _idsPerDay = 40;

List<PlannedReminder> planReminders({
  required DateTime now,
  required ReminderSettings settings,
  required PrayerController prayer,
  required KhatmaController khatma,
  required int hijriOffset,
  int days = 10,
  int limit = maxPlannedReminders,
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
          id: d * _idsPerDay + type.index + slot,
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

    final times = [
      for (final p in prayer.timesFor(day))
        if (p.prayer != Prayer.sunrise)
          isFridayPrayer(p.prayer, day)
              ? (prayer: p.prayer, name: t.prayerJumuah, time: mosqueFridayTime(day, prayer, settings) ?? p.time)
              : (prayer: p.prayer, name: p.name, time: p.time),
    ];
    if (adhanOn) {
      for (var i = 0; i < times.length; i++) {
        if (!settings.isAdhanOn(i) || (i == maghribIndex && iftarReplacesMaghrib)) continue;
        final p = times[i];
        add(Reminder.adhan, p.time, t.adhanTitle(p.name), t.adhanBody(p.name), 'prayer', slot: i, adhan: sound);
      }
    }

    for (var i = 0; i < times.length; i++) {
      if (!settings.isAdhanOn(i)) continue;
      final p = times[i];
      final before = settings.minutesBefore(Reminder.beforeAdhan);
      add(
        Reminder.beforeAdhan,
        p.time.subtract(Duration(minutes: before)),
        t.beforeAdhanTitle(before, arNum(before), p.name),
        t.beforeAdhanBody(formatTime(p.time)),
        'prayer',
        slot: 13 + i,
      );

      final alert = settings.iqamaAlertAt(i, p.time);
      // The Friday prayer follows the khutbah, not a set iqama.
      if (alert == null || isFridayPrayer(p.prayer, day)) continue;
      final left = settings.minutesBefore(Reminder.beforeIqama);
      add(
        Reminder.beforeIqama,
        alert,
        t.beforeIqamaTitle(left, arNum(left), p.name),
        t.beforeIqamaBody(formatTime(p.time.add(Duration(minutes: settings.iqamaDelay(i))))),
        'prayer',
        slot: 22 + i,
      );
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
      final index = daysBetween(plan.startDate, day);
      final inPlan = index >= 0 && index < plan.days;
      final doneToday = d == 0 && !khatma.notStartedYet && khatma.todayRatio >= 1;
      if (inPlan && !doneToday) {
        final body = d == 0 && !khatma.notStartedYet
            ? khatma.wirdPages(t, t.wirdBodyPages)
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
  if (result.length <= limit) return result;
  final end = now.add(_extrasWindow);
  final kept = result.where((r) => !_isExtra(r.type) || r.at.isBefore(end)).toList();
  if (kept.length <= limit) return kept;
  final extras = kept.where((r) => _isExtra(r.type)).length;
  var room = limit - extras;
  return kept.where((r) => _isExtra(r.type) || room-- > 0).toList();
}

bool _isExtra(Reminder r) => r == Reminder.beforeAdhan || r == Reminder.beforeIqama;
