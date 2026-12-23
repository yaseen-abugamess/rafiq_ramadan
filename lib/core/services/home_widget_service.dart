import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../state/khatma_controller.dart';
import '../state/prayer_controller.dart';
import '../state/prayer_stage.dart';
import '../state/reminder_settings.dart';
import '../utils/arabic.dart';
import '../utils/hijri_date.dart';

class WidgetEvent {
  const WidgetEvent(this.label, this.caption, this.at, this.target);

  final String label;
  final String caption;

  /// Shown until then.
  final DateTime at;

  /// Counted down to; null for no countdown.
  final DateTime? target;

  Map<String, Object> toJson() => {
    'l': label,
    'c': caption,
    't': at.millisecondsSinceEpoch,
    'd': target?.millisecondsSinceEpoch ?? 0,
  };
}

List<WidgetEvent> widgetEvents({
  required DateTime now,
  required PrayerController prayer,
  required ReminderSettings reminders,
  required int hijriOffset,
  int days = 3,
}) => [
  for (final s in prayerStages(now: now, prayer: prayer, reminders: reminders, hijriOffset: hijriOffset, days: days))
    WidgetEvent(s.label, s.caption, s.end, s.target),
];

class HomeWidgetService {
  static const appGroupId = 'group.com.sadaqah.rafiqRamadan';
  static const androidName = 'RamadanWidgetProvider';
  static const iOSName = 'RamadanWidget';

  Future<void> init() async {
    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroupId);
  }

  Future<void> update({
    required PrayerController prayer,
    required ReminderSettings reminders,
    required KhatmaController khatma,
    required int hijriOffset,
  }) async {
    final now = DateTime.now();
    final events = widgetEvents(now: now, prayer: prayer, reminders: reminders, hijriOffset: hijriOffset);

    final t = AppLang.tr;
    String wird;
    var progress = -1;
    if (!khatma.isActive) {
      wird = t.khatmaSetupTitle;
    } else if (khatma.isFinished) {
      wird = t.widgetKhatmaDone;
      progress = 100;
    } else if (khatma.notStartedYet) {
      wird = t.widgetStartsIn(-khatma.dayIndex, arNum(-khatma.dayIndex));
    } else {
      wird = khatma.wirdPages(t, t.widgetWird);
      progress = (khatma.todayRatio * 100).round();
    }

    try {
      await HomeWidget.saveWidgetData<String>('w.hijri', HijriDate(hijriOffset).label);
      await HomeWidget.saveWidgetData<String>('w.events', jsonEncode(events.map((e) => e.toJson()).toList()));
      await HomeWidget.saveWidgetData<String>('w.wird', wird);
      await HomeWidget.saveWidgetData<int>('w.progress', progress);
      await HomeWidget.updateWidget(androidName: androidName, iOSName: iOSName);
      if (Platform.isAndroid && events.isNotEmpty) {
        await HomeWidget.scheduleWidgetUpdates(
          events.map((e) => e.at.add(const Duration(seconds: 1))).toList(),
          androidName: androidName,
        );
      }
    } catch (_) {}
  }
}
