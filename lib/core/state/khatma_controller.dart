import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_repository.dart';
import '../utils/arabic.dart';

class KhatmaPlan {
  const KhatmaPlan({
    required this.count,
    required this.days,
    required this.startDate,
    this.dedication = '',
  });

  final int count;
  final int days;
  final DateTime startDate;
  final String dedication;

  int get totalPages => QuranRepository.totalPages * count;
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
  }

  final SharedPreferences _prefs;

  KhatmaPlan? _plan;
  int _progress = 0;
  int _dayStartProgress = 0;
  String? _dayStartDate;

  KhatmaPlan? get plan => _plan;
  bool get isActive => _plan != null;
  int get progress => _progress;
  bool get isFinished => _plan != null && _progress >= _plan!.totalPages;
  double get overallRatio => _plan == null ? 0 : _progress / _plan!.totalPages;
  int get completedKhatmas => _progress ~/ QuranRepository.totalPages;

  int get dayIndex {
    if (_plan == null) return 0;
    return dateOnly(DateTime.now()).difference(dateOnly(_plan!.startDate)).inDays;
  }

  bool get notStartedYet => dayIndex < 0;
  int get daysLeft => _plan == null ? 0 : (_plan!.days - dayIndex).clamp(1, _plan!.days);

  int get todayTarget {
    _syncDay();
    if (_plan == null || notStartedYet) return 0;
    final remaining = _plan!.totalPages - _dayStartProgress;
    if (remaining <= 0) return 0;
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

  int get nextPage => _toPage(_progress + 1);

  int _toPage(int absolute) => ((absolute - 1) % QuranRepository.totalPages) + 1;

  void _syncDay() {
    final today = dateOnly(DateTime.now()).toIso8601String();
    if (_dayStartDate == today) return;
    _dayStartDate = today;
    _dayStartProgress = _progress;
    _prefs.setString('k.dayStartDate', today);
    _prefs.setInt('k.dayStartProgress', _dayStartProgress);
  }

  Future<void> start(KhatmaPlan plan) async {
    _plan = plan;
    _progress = 0;
    _dayStartProgress = 0;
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
    for (final key in ['k.start', 'k.count', 'k.days', 'k.dedication', 'k.progress', 'k.dayStartProgress', 'k.dayStartDate']) {
      await _prefs.remove(key);
    }
    notifyListeners();
  }

  void onPageRead(int page) {
    if (_plan == null || notStartedYet || isFinished) return;
    if (page != nextPage) return;
    _syncDay();
    _progress++;
    _save();
  }

  void markTodayDone() {
    if (_plan == null) return;
    _syncDay();
    final target = _dayStartProgress + todayTarget;
    if (_progress < target) {
      _progress = target;
      _save();
    }
  }

  void _save() {
    _prefs.setInt('k.progress', _progress);
    _prefs.setInt('k.dayStartProgress', _dayStartProgress);
    notifyListeners();
  }
}
