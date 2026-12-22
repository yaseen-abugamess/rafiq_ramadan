import 'package:hijri/hijri_calendar.dart';

import 'arabic.dart';

class HijriDate {
  HijriDate(int offset) : this.forDate(DateTime.now(), offset);

  HijriDate.forDate(DateTime date, int offset) {
    HijriCalendar.setLocal(AppLang.isEnglish ? 'en' : 'ar');
    _h = HijriCalendar.fromDate(date.add(Duration(days: offset)));
  }

  late final HijriCalendar _h;

  int get day => _h.hDay;
  int get month => _h.hMonth;
  int get year => _h.hYear;
  bool get isRamadan => month == 9;
  bool get isLastTen => isRamadan && day >= 21;

  String get label => '${arNum(day)} ${_h.getLongMonthName()} ${arNum(year)} ${AppLang.tr.hijriSuffix}';

  static DateTime nextRamadanStart(int offset) {
    final h = HijriDate(offset);
    final year = h.month > 9 ? h.year + 1 : h.year;
    final start = HijriCalendar().hijriToGregorian(year, 9, 1);
    return start.subtract(Duration(days: offset));
  }
}
