import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../state/khatma_controller.dart';
import '../state/prayer_controller.dart';
import '../utils/arabic.dart';
import '../utils/hijri_date.dart';

class WidgetEvent {
  const WidgetEvent(this.label, this.caption, this.at);

  final String label;
  final String caption;
  final DateTime at;

  Map<String, Object> toJson() => {'l': label, 'c': caption, 't': at.millisecondsSinceEpoch};
}

List<WidgetEvent> widgetEvents({
  required DateTime now,
  required PrayerController prayer,
  required int hijriOffset,
  int days = 3,
}) {
  final events = <WidgetEvent>[];
  final today = dateOnly(now);
  for (var d = 0; d < days; d++) {
    final day = today.add(Duration(days: d));
    if (HijriDate.forDate(day, hijriOffset).isRamadan) {
      final fajr = prayer.fajr(day);
      final maghrib = prayer.maghrib(day);
      events.add(WidgetEvent('متبقي على الإمساك', 'الفجر ${formatTime(fajr)}', fajr));
      events.add(WidgetEvent('متبقي على الإفطار', 'المغرب ${formatTime(maghrib)}', maghrib));
    } else {
      for (final p in prayer.timesFor(day)) {
        if (p.name == 'الشروق') continue;
        events.add(WidgetEvent('الصلاة القادمة: ${p.name}', formatTime(p.time), p.time));
      }
    }
  }
  return events.where((e) => e.at.isAfter(now)).toList();
}

class HomeWidgetService {
  static const appGroupId = 'group.com.sadaqah.rafiqRamadan';
  static const androidName = 'RamadanWidgetProvider';
  static const iOSName = 'RamadanWidget';

  Future<void> init() async {
    if (Platform.isIOS) await HomeWidget.setAppGroupId(appGroupId);
  }

  Future<void> update({
    required PrayerController prayer,
    required KhatmaController khatma,
    required int hijriOffset,
  }) async {
    final now = DateTime.now();
    final events = widgetEvents(now: now, prayer: prayer, hijriOffset: hijriOffset);

    String wird;
    var progress = -1;
    if (!khatma.isActive) {
      wird = 'خطّط ختمتك في رمضان';
    } else if (khatma.isFinished) {
      wird = 'أتممت ختمتك، تقبّل الله منك';
      progress = 100;
    } else if (khatma.notStartedYet) {
      wird = 'تبدأ الختمة بعد ${arNum(-khatma.dayIndex)} يوم';
    } else {
      wird = 'وِرد اليوم: ص ${arNum(khatma.todayFromPage)} - ${arNum(khatma.todayToPage)}';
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
