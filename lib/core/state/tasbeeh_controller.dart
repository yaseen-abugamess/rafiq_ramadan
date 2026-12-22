import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../utils/arabic.dart';

class TasbeehStep {
  const TasbeehStep(this.text, this.target);

  final String text;
  final int target;
}

/// What a tap did, so the screen can pick a matching vibration and animation.
enum TasbeehEvent {
  tick,

  /// Open count passed a multiple of [TasbeehController.openMilestone].
  milestone,

  /// The target was reached: the count went back to zero and a new round began.
  round,

  /// The last step of the after-prayer sequence was finished.
  sequenceDone,
}

class TasbeehController extends ChangeNotifier {
  TasbeehController(this._prefs) {
    _phrase = (_prefs.getInt('t.phrase') ?? 1).clamp(0, phrases.length);
    _target = _prefs.getInt('t.target') ?? 33;
    if (!targets.contains(_target)) _target = 33;
    _count = _prefs.getInt('t.count') ?? 0;
    _rounds = _prefs.getInt('t.rounds') ?? 0;
    _step = _prefs.getInt('t.step') ?? 0;
    _vibrate = _prefs.getBool('t.vibrate') ?? true;
    _sound = _prefs.getBool('t.sound') ?? false;
    _today = _prefs.getInt('t.today') ?? 0;
    _todayDate = _prefs.getString('t.todayDate');
  }

  /// Index 0 is the after-prayer sequence; the rest are single phrases.
  static const phrases = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَٰهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  ];

  /// Tasbeeh after prayer, as in Sahih Muslim (597): 33 + 33 + 33, completed to a hundred.
  static const afterPrayer = [
    TasbeehStep('سُبْحَانَ اللَّهِ', 33),
    TasbeehStep('الْحَمْدُ لِلَّهِ', 33),
    TasbeehStep('اللَّهُ أَكْبَرُ', 33),
    TasbeehStep(
      'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
      1,
    ),
  ];

  static const targets = [33, 100, 1000, 0];
  static const openMilestone = 100;

  final SharedPreferences _prefs;

  late int _phrase;
  late int _target;
  late int _count;
  late int _rounds;
  late int _step;
  late bool _vibrate;
  late bool _sound;
  late int _today;
  String? _todayDate;
  final List<(int, int, int)> _history = [];

  /// 0 = after-prayer sequence, 1.. = [phrases] index + 1.
  int get selection => _phrase;
  bool get isSequence => _phrase == 0;
  int get step => _step;
  String get text => isSequence ? afterPrayer[_step].text : phrases[_phrase - 1];

  /// 0 means open (no target).
  int get target => isSequence ? afterPrayer[_step].target : _target;
  int get selectedTarget => _target;
  int get count => _count;

  /// Completed rounds for a single phrase, or finished sequences.
  int get rounds => _rounds;

  /// Everything counted in this session of the current phrase.
  int get total => isSequence ? _sequenceDone() + _count : _rounds * target + _count;
  int get today {
    _syncDay();
    return _today;
  }

  double get ratio => target == 0 ? (_count % openMilestone) / openMilestone : _count / target;
  bool get vibrate => _vibrate;
  bool get sound => _sound;
  bool get canUndo => _history.isNotEmpty;

  int _sequenceDone() {
    var sum = 0;
    for (var i = 0; i < _step; i++) {
      sum += afterPrayer[i].target;
    }
    return sum;
  }

  TasbeehEvent tap() {
    _history.add((_count, _rounds, _step));
    if (_history.length > 50) _history.removeAt(0);
    _syncDay();
    _today++;
    _count++;

    var event = TasbeehEvent.tick;
    if (target == 0) {
      if (_count % openMilestone == 0) event = TasbeehEvent.milestone;
    } else if (_count >= target) {
      _count = 0;
      if (isSequence) {
        if (_step == afterPrayer.length - 1) {
          _step = 0;
          _rounds++;
          event = TasbeehEvent.sequenceDone;
        } else {
          _step++;
          event = TasbeehEvent.round;
        }
      } else {
        _rounds++;
        event = TasbeehEvent.round;
      }
    }
    _save();
    return event;
  }

  void undo() {
    if (_history.isEmpty) return;
    final (count, rounds, step) = _history.removeLast();
    _count = count;
    _rounds = rounds;
    _step = step;
    _syncDay();
    if (_today > 0) _today--;
    _save();
  }

  void reset() {
    _count = 0;
    _rounds = 0;
    _step = 0;
    _history.clear();
    _save();
  }

  void select(int selection) {
    if (selection == _phrase) return;
    _phrase = selection;
    _prefs.setInt('t.phrase', selection);
    reset();
  }

  void setTarget(int target) {
    if (target == _target) return;
    _target = target;
    _prefs.setInt('t.target', target);
    reset();
  }

  void setVibrate(bool value) {
    _vibrate = value;
    _prefs.setBool('t.vibrate', value);
    notifyListeners();
  }

  void setSound(bool value) {
    _sound = value;
    _prefs.setBool('t.sound', value);
    notifyListeners();
  }

  void _syncDay() {
    final date = dateOnly(DateTime.now()).toIso8601String();
    if (_todayDate == date) return;
    _todayDate = date;
    _today = 0;
    _prefs.setString('t.todayDate', date);
  }

  void _save() {
    _prefs.setInt('t.count', _count);
    _prefs.setInt('t.rounds', _rounds);
    _prefs.setInt('t.step', _step);
    _prefs.setInt('t.today', _today);
    notifyListeners();
  }
}
