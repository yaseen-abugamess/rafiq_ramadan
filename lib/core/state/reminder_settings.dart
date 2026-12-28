import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/family_link.dart';
import '../data/mosque_link.dart';

enum Reminder { suhoor, iftar, wird, morning, evening, adhan, lastTen, beforeAdhan, beforeIqama }

class ReminderSettings extends ChangeNotifier {
  ReminderSettings(this._prefs) {
    _enabled = _prefs.getBool('n.enabled') ?? false;
    _suhoorMinutes = _prefs.getInt('n.suhoorMinutes') ?? 45;
    final wird = _prefs.getInt('n.wirdTime') ?? 21 * 60;
    _wirdTime = TimeOfDay(hour: wird ~/ 60, minute: wird % 60);
  }

  static const suhoorOptions = [30, 45, 60, 90];

  final SharedPreferences _prefs;

  late bool _enabled;
  late int _suhoorMinutes;
  late TimeOfDay _wirdTime;
  bool _exactAllowed = true;

  bool get enabled => _enabled;
  int get suhoorMinutes => _suhoorMinutes;
  TimeOfDay get wirdTime => _wirdTime;
  bool get exactAllowed => _exactAllowed;

  bool isOn(Reminder r) => _prefs.getBool('n.${r.name}') ?? true;

  void setEnabled(bool value) {
    _enabled = value;
    _prefs.setBool('n.enabled', value);
    notifyListeners();
  }

  void toggle(Reminder r, bool value) {
    _prefs.setBool('n.${r.name}', value);
    notifyListeners();
  }

  bool isAdhanOn(int prayer) => _prefs.getBool('n.adhan.$prayer') ?? true;

  void toggleAdhan(int prayer, bool value) {
    _prefs.setBool('n.adhan.$prayer', value);
    notifyListeners();
  }

  bool get adhanSound => _prefs.getBool('n.adhanSound') ?? true;

  void setAdhanSound(bool value) {
    _prefs.setBool('n.adhanSound', value);
    notifyListeners();
  }

  static const maxBefore = 30;
  static const maxIqama = MosqueLink.maxIqama;

  /// Minutes from adhan to iqama, in the order of [Prayer.obligatory].
  static const _iqamaDefaults = [20, 20, 20, 10, 20];

  /// How long before the adhan or iqama its alert comes.
  int minutesBefore(Reminder r) => _prefs.getInt('n.${r.name}.minutes') ?? 5;

  void setMinutesBefore(Reminder r, int minutes) {
    _prefs.setInt('n.${r.name}.minutes', minutes.clamp(1, maxBefore));
    notifyListeners();
  }

  int iqamaDelay(int prayer) => _prefs.getInt('n.iqama.$prayer') ?? _iqamaDefaults[prayer];

  void setIqamaDelay(int prayer, int minutes) {
    _prefs.setInt('n.iqama.$prayer', minutes.clamp(1, maxIqama));
    notifyListeners();
  }

  /// When the user's mosque calls the Friday prayer; null for the time of dhuhr.
  TimeOfDay? get fridayTime {
    final minutes = _prefs.getInt('n.fridayTime');
    return minutes == null ? null : TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }

  void setFridayTime(TimeOfDay? time) {
    if (time == null) {
      _prefs.remove('n.fridayTime');
    } else {
      _prefs.setInt('n.fridayTime', time.hour * 60 + time.minute);
    }
    notifyListeners();
  }

  /// The mosque these times are for; empty until the user names one.
  String get mosqueName => _prefs.getString('n.mosqueName') ?? '';

  void setMosqueName(String name) {
    _prefs.setString('n.mosqueName', FamilyLink.cleanName(name));
    notifyListeners();
  }

  /// The user's mosque times, ready to share.
  MosqueLink get mosque {
    final friday = fridayTime;
    return MosqueLink(
      name: mosqueName,
      iqama: [for (var i = 0; i < _iqamaDefaults.length; i++) iqamaDelay(i)],
      friday: friday == null ? null : friday.hour * 60 + friday.minute,
    );
  }

  void applyMosque(MosqueLink mosque) {
    for (final (i, minutes) in mosque.iqama.indexed) {
      _prefs.setInt('n.iqama.$i', minutes);
    }
    _prefs.setString('n.mosqueName', mosque.name);
    final friday = mosque.friday;
    setFridayTime(friday == null ? null : TimeOfDay(hour: friday ~/ 60, minute: friday % 60));
  }

  /// Null when the alert would come no later than the adhan itself.
  DateTime? iqamaAlertAt(int prayer, DateTime adhan) {
    final minutes = iqamaDelay(prayer) - minutesBefore(Reminder.beforeIqama);
    return minutes > 0 ? adhan.add(Duration(minutes: minutes)) : null;
  }

  void setSuhoorMinutes(int minutes) {
    _suhoorMinutes = minutes;
    _prefs.setInt('n.suhoorMinutes', minutes);
    notifyListeners();
  }

  void setWirdTime(TimeOfDay time) {
    _wirdTime = time;
    _prefs.setInt('n.wirdTime', time.hour * 60 + time.minute);
    notifyListeners();
  }

  void setExactAllowed(bool value) {
    if (value == _exactAllowed) return;
    _exactAllowed = value;
    notifyListeners();
  }
}
