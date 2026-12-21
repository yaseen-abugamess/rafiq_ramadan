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
  });

  final int id;
  final Reminder type;
  final DateTime at;
  final String title;
  final String body;
  final String payload;
}

List<PlannedReminder> planReminders({
  required DateTime now,
  required ReminderSettings settings,
  required PrayerController prayer,
  required KhatmaController khatma,
  required int hijriOffset,
  int days = 10,
}) {
  if (!settings.enabled) return const [];
  final result = <PlannedReminder>[];
  final today = dateOnly(now);

  for (var d = 0; d < days; d++) {
    final day = today.add(Duration(days: d));
    final ramadan = HijriDate.forDate(day, hijriOffset).isRamadan;
    final fajr = prayer.fajr(day);

    void add(Reminder type, DateTime at, String title, String body, String payload) {
      if (!settings.isOn(type) || !at.isAfter(now)) return;
      result.add(PlannedReminder(
        id: d * 10 + type.index,
        type: type,
        at: at,
        title: title,
        body: body,
        payload: payload,
      ));
    }

    if (ramadan) {
      add(
        Reminder.suhoor,
        fajr.subtract(Duration(minutes: settings.suhoorMinutes)),
        'السحور',
        'بقي ${arNum(settings.suhoorMinutes)} دقيقة على الإمساك. «تسحّروا فإن في السحور بركة»',
        'fasting',
      );
      add(
        Reminder.iftar,
        prayer.maghrib(day),
        'حان وقت الإفطار',
        'ذَهَبَ الظَّمَأُ، وَابْتَلَّتِ الْعُرُوقُ، وَثَبَتَ الْأَجْرُ إِنْ شَاءَ اللَّهُ',
        'fasting',
      );
    }

    add(Reminder.morning, fajr.add(const Duration(minutes: 20)), 'أذكار الصباح', 'ابدأ يومك بذكر الله', 'morning');
    add(Reminder.evening, prayer.asr(day).add(const Duration(minutes: 30)), 'أذكار المساء', 'حصّن مساءك بذكر الله', 'evening');

    final plan = khatma.plan;
    if (plan != null && !khatma.isFinished) {
      final index = day.difference(dateOnly(plan.startDate)).inDays;
      final inPlan = index >= 0 && index < plan.days;
      final doneToday = d == 0 && !khatma.notStartedYet && khatma.todayRatio >= 1;
      if (inPlan && !doneToday) {
        final body = d == 0 && !khatma.notStartedYet
            ? 'وِردك اليوم من صفحة ${arNum(khatma.todayFromPage)} إلى صفحة ${arNum(khatma.todayToPage)}'
            : 'لا تنسَ وِردك من القرآن اليوم';
        add(
          Reminder.wird,
          DateTime(day.year, day.month, day.day, settings.wirdTime.hour, settings.wirdTime.minute),
          'وِرد اليوم',
          body,
          'mushaf',
        );
      }
    }
  }

  return result;
}
