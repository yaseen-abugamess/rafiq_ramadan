import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';
import '../data/quran_repository.dart';
import '../utils/arabic.dart';

class KhatmaPlan {
  const KhatmaPlan({required this.count, required this.days, required this.startDate, this.dedication = ''});

  static const maxCount = 10;

  final int count;
  final int days;
  final DateTime startDate;
  final String dedication;

  int get totalPages => QuranRepository.totalPages * count;

  KhatmaPlan copyWith({int? count, int? days}) =>
      KhatmaPlan(count: count ?? this.count, days: days ?? this.days, startDate: startDate, dedication: dedication);
}

class KhatmaController extends ChangeNotifier {
  KhatmaController(this._prefs) {
    final start = _prefs.getString('k.start');
    if (start != null) {
      _plan = KhatmaPlan(
        count: _prefs.getInt('k.count') ?? 1,
        days: _prefs.getInt('k.days') ?? 30,
        startDate: DateTime.parse(start),
        dedication: _prefs.getString('k.dedication') ?? '',
      );
    }
    _progress = _prefs.getInt('k.progress') ?? 0;
    _dayStartProgress = _prefs.getInt('k.dayStartProgress') ?? 0;
    _dayStartDate = _prefs.getString('k.dayStartDate');
    _listenedToday = _prefs.getInt('k.listenedToday') ?? 0;
    _lastByReading = _prefs.getBool('k.lastByReading') ?? false;
  }

  final SharedPreferences _prefs;

  KhatmaPlan? _plan;
  int _progress = 0;
  int _dayStartProgress = 0;
  String? _dayStartDate;
  int _listenedToday = 0;
  bool _lastByReading = false;

  KhatmaPlan? get plan => _plan;
  bool get isActive => _plan != null;
  int get progress => _progress;
  bool get isFinished => _plan != null && _progress >= _plan!.totalPages;
  double get overallRatio => _plan == null ? 0 : _progress / _plan!.totalPages;
  int get completedKhatmas => _progress ~/ QuranRepository.totalPages;

  int get dayIndex {
    if (_plan == null) return 0;
    return daysBetween(_plan!.startDate, DateTime.now());
  }

  bool get notStartedYet => dayIndex < 0;

  /// The plan's days have passed and pages are left.
  bool get isOverdue => _plan != null && !isFinished && dayIndex >= _plan!.days;
  int get daysLeft => _plan == null || isOverdue ? 0 : (_plan!.days - dayIndex).clamp(1, _plan!.days);

  // Where the current pace was agreed: the start of the plan, or the last time
  // the user adjusted it after missing days.
  int get _baseDay => _prefs.getInt('k.baseDay') ?? 0;
  int get _baseProgress => _prefs.getInt('k.baseProgress') ?? 0;

  /// Pages a day when nothing is missed.
  int get usualPace {
    final plan = _plan;
    if (plan == null) return 0;
    final days = plan.days - _baseDay;
    return days <= 0 ? plan.totalPages : ((plan.totalPages - _baseProgress) / days).ceil();
  }

  /// Pages that should have been done before today and were not.
  int get missedPages {
    _syncDay();
    final plan = _plan;
    if (plan == null || notStartedYet || isFinished) return 0;
    if (isOverdue) return plan.totalPages - _dayStartProgress;
    final days = plan.days - _baseDay;
    if (days <= 0) return 0;
    final expected = _baseProgress + (plan.totalPages - _baseProgress) * (dayIndex - _baseDay) ~/ days;
    return (expected - _dayStartProgress).clamp(0, plan.totalPages);
  }

  /// Worth telling the user: at least a whole day behind.
  bool get needsAdjusting => missedPages > 0 && (isOverdue || missedPages >= usualPace) && todayRatio < 1;

  /// Days to add for the wird to go back to its usual size.
  int get extraDays {
    final plan = _plan;
    if (plan == null || missedPages == 0) return 0;
    final needed = ((plan.totalPages - _dayStartProgress) / usualPace).ceil();
    return (dayIndex + needed - plan.days).clamp(0, 3650);
  }

  /// Fewer khatmas that fit the days left at the usual pace, or null.
  int? get fewerKhatmas {
    final plan = _plan;
    if (plan == null || isOverdue || missedPages == 0) return null;
    final reachable = (_dayStartProgress + usualPace * daysLeft) ~/ QuranRepository.totalPages;
    return reachable >= 1 && reachable < plan.count && reachable * QuranRepository.totalPages > _progress
        ? reachable
        : null;
  }

  /// Keeps the end date: what was missed stays spread over the days left.
  Future<void> acceptPace() => _adjust(_plan!);

  Future<void> addExtraDays() => _adjust(_plan!.copyWith(days: _plan!.days + extraDays));

  Future<void> reduceKhatmas() async {
    final count = fewerKhatmas;
    if (count != null) await _adjust(_plan!.copyWith(count: count));
  }

  Future<void> _adjust(KhatmaPlan plan) async {
    _syncDay();
    _plan = plan;
    await _prefs.setInt('k.count', plan.count);
    await _prefs.setInt('k.days', plan.days);
    await _prefs.setInt('k.baseDay', dayIndex);
    await _prefs.setInt('k.baseProgress', _dayStartProgress);
    notifyListeners();
  }

  int get todayTarget {
    _syncDay();
    if (_plan == null || notStartedYet) return 0;
    final remaining = _plan!.totalPages - _dayStartProgress;
    if (remaining <= 0) return 0;
    // Past the end the wird keeps its usual size instead of taking all that is left.
    if (isOverdue) return remaining < usualPace ? remaining : usualPace;
    return (remaining / daysLeft).ceil();
  }

  int get todayDone {
    _syncDay();
    return (_progress - _dayStartProgress).clamp(0, todayTarget);
  }

  double get todayRatio => todayTarget == 0 ? 1 : todayDone / todayTarget;

  int get todayFromPage {
    _syncDay();
    return _toPage(_dayStartProgress + 1);
  }

  int get todayToPage {
    _syncDay();
    return _toPage(_dayStartProgress + todayTarget);
  }

  /// More than the whole mushaf in one day, where a page range would mislead.
  bool get _wirdIsLong => todayTarget > QuranRepository.totalPages;

  /// Today's pages in words. [range] is the wording for an ordinary day.
  String wirdPages(AppLocalizations t, String Function(String from, String to) range) => _wirdIsLong
      ? t.wirdLong(arNum(todayTarget), arNum(todayFromPage))
      : range(arNum(todayFromPage), arNum(todayToPage));

  /// Pages of today's wird completed by listening rather than reading.
  int get listenedToday {
    _syncDay();
    return _listenedToday.clamp(0, todayDone);
  }

  /// The page counted last, if it was counted by opening it in the mushaf.
  int? get lastReadPage => _lastByReading && _progress > 0 ? _toPage(_progress) : null;

  /// The next verse to hear, if listening stopped partway through the next page.
  AyahRef? get listenResume {
    final parts = _prefs.getString('k.listenAt')?.split(':').map(int.parse).toList();
    if (parts == null) return null;
    final ayah = AyahRef(parts[0], parts[1]);
    return ayah.page == nextPage && !_lastByReading ? ayah : null;
  }

  void saveListenPosition(AyahRef next) {
    _lastByReading = false;
    _prefs.setBool('k.lastByReading', false);
    _prefs.setString('k.listenAt', '${next.surah}:${next.verse}');
  }

  int get nextPage => _toPage(_progress + 1);

  int _toPage(int absolute) => ((absolute - 1) % QuranRepository.totalPages) + 1;

  void _syncDay() {
    final today = dateOnly(DateTime.now()).toIso8601String();
    if (_dayStartDate == today) return;
    _dayStartDate = today;
    _dayStartProgress = _progress;
    _listenedToday = 0;
    _prefs.setInt('k.listenedToday', 0);
    _prefs.setString('k.dayStartDate', today);
    _prefs.setInt('k.dayStartProgress', _dayStartProgress);
  }

  Future<void> start(KhatmaPlan plan) async {
    _plan = plan;
    _progress = 0;
    _dayStartProgress = 0;
    _listenedToday = 0;
    _lastByReading = false;
    for (final key in ['k.listenAt', 'k.baseDay', 'k.baseProgress']) {
      await _prefs.remove(key);
    }
    _dayStartDate = dateOnly(DateTime.now()).toIso8601String();
    await _prefs.setString('k.start', dateOnly(plan.startDate).toIso8601String());
    await _prefs.setInt('k.count', plan.count);
    await _prefs.setInt('k.days', plan.days);
    await _prefs.setString('k.dedication', plan.dedication);
    _save();
  }

  Future<void> reset() async {
    _plan = null;
    _progress = 0;
    _listenedToday = 0;
    _lastByReading = false;
    for (final key in [
      'k.listenAt',
      'k.baseDay',
      'k.baseProgress',
      'k.listenedToday',
      'k.lastByReading',
      'k.start',
      'k.count',
      'k.days',
      'k.dedication',
      'k.progress',
      'k.dayStartProgress',
      'k.dayStartDate',
    ]) {
      await _prefs.remove(key);
    }
    notifyListeners();
  }

  void onPageRead(int page) => _onPageDone(page, listened: false);

  void onPageListened(int page) => _onPageDone(page, listened: true);

  void _onPageDone(int page, {required bool listened}) {
    if (_plan == null || notStartedYet || isFinished) return;
    if (page != nextPage) return;
    _syncDay();
    _progress++;
    if (listened) _listenedToday++;
    _lastByReading = !listened;
    _save();
  }

  void markTodayDone() {
    if (_plan == null) return;
    _syncDay();
    final target = _dayStartProgress + todayTarget;
    if (_progress < target) {
      _progress = target;
      _lastByReading = false;
      _save();
    }
  }

  void _save() {
    _prefs.setInt('k.progress', _progress);
    _prefs.setInt('k.dayStartProgress', _dayStartProgress);
    _prefs.setInt('k.listenedToday', _listenedToday);
    _prefs.setBool('k.lastByReading', _lastByReading);
    notifyListeners();
  }
}
