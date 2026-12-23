import '../utils/arabic.dart';
import '../utils/hijri_date.dart';
import 'prayer_controller.dart';
import 'reminder_settings.dart';

enum StageKind { adhan, iqama, praying, imsak, iftar }

/// What the Today card and the home screen widget show until [end].
class PrayerStage {
  const PrayerStage({
    required this.kind,
    required this.prayer,
    required this.adhan,
    required this.at,
    required this.end,
    this.friday = false,
  });

  /// How long a prayer stays on screen after its iqama.
  static const afterIqama = Duration(minutes: 30);

  final StageKind kind;

  /// The prayer this stage leads to or belongs to, and its adhan.
  final Prayer prayer;
  final DateTime adhan;

  /// The time shown: what is counted down to or, while praying, the iqama.
  final DateTime at;
  final DateTime end;

  /// The Friday prayer follows the khutbah, so it has no set iqama.
  final bool friday;

  /// Null when there is nothing to count down to.
  DateTime? get target => kind == StageKind.praying ? null : at;

  String get label {
    final t = AppLang.tr;
    return switch (kind) {
      StageKind.adhan => t.nextPrayer(prayer.label),
      StageKind.iqama => t.untilIqama(prayer.label),
      StageKind.praying => friday ? t.fridayPrayerTime : t.prayerTimeNow(prayer.label),
      StageKind.imsak => t.untilImsak,
      StageKind.iftar => t.untilIftar,
    };
  }

  String get caption {
    final time = formatTime(at);
    return switch (kind) {
      StageKind.adhan || StageKind.iqama => time,
      StageKind.praying => friday ? AppLang.tr.adhanAt(time) : AppLang.tr.iqamaAt(time),
      StageKind.imsak => '${Prayer.fajr.label} $time',
      StageKind.iftar => '${Prayer.maghrib.label} $time',
    };
  }
}

bool isFridayPrayer(Prayer prayer, DateTime day) => prayer == Prayer.dhuhr && day.weekday == DateTime.friday;

/// The stages from the one at [now] to the end of the last of [days] days, each starting where the one before it ends.
Iterable<PrayerStage> prayerStages({
  required DateTime now,
  required PrayerController prayer,
  required ReminderSettings reminders,
  required int hijriOffset,
  int days = 2,
}) sync* {
  bool ramadan(DateTime day) => HijriDate.forDate(day, hijriOffset).isRamadan;

  // Far north, isha can last past midnight: start from yesterday.
  for (var d = -1; d < days; d++) {
    final day = DateTime(now.year, now.month, now.day + d);
    final tomorrow = DateTime(now.year, now.month, now.day + d + 1);
    final times = prayer.timesFor(day);
    final nextFajr = prayer.fajr(tomorrow);
    if (!nextFajr.isAfter(now)) continue;
    final fasting = ramadan(day);

    var index = 0;
    for (var i = 0; i < times.length; i++) {
      final p = times[i].prayer;
      if (p == Prayer.sunrise) continue;
      final adhan = times[i].time;
      final delay = Duration(minutes: reminders.iqamaDelay(index++));

      if (adhan.isAfter(now)) {
        final (kind, at) = switch (p) {
          Prayer.fajr when fasting => (StageKind.imsak, adhan),
          Prayer.dhuhr || Prayer.asr || Prayer.maghrib when fasting => (StageKind.iftar, prayer.maghrib(day)),
          Prayer.isha when fasting && ramadan(tomorrow) => (StageKind.imsak, nextFajr),
          _ => (StageKind.adhan, adhan),
        };
        yield PrayerStage(kind: kind, prayer: p, adhan: adhan, at: at, end: adhan);
      }

      // Never past the next adhan, nor past sunrise for fajr.
      final limit = i + 1 < times.length ? times[i + 1].time : nextFajr;
      DateTime capped(DateTime t) => t.isAfter(limit) ? limit : t;
      final friday = isFridayPrayer(p, day);
      final iqama = adhan.add(delay);
      final iqamaEnd = friday ? adhan : capped(iqama);
      final end = capped(iqama.add(PrayerStage.afterIqama));
      if (iqamaEnd.isAfter(now) && iqamaEnd.isAfter(adhan)) {
        yield PrayerStage(kind: StageKind.iqama, prayer: p, adhan: adhan, at: iqama, end: iqamaEnd);
      }
      if (end.isAfter(now) && end.isAfter(iqamaEnd)) {
        yield PrayerStage(
          kind: StageKind.praying,
          prayer: p,
          adhan: adhan,
          at: friday ? adhan : iqama,
          end: end,
          friday: friday,
        );
      }
    }
  }
}
