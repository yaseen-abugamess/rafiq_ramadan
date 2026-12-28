import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/city_finder.dart';
import '../services/location_service.dart';
import '../utils/arabic.dart';

enum Prayer {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  String get label {
    final t = AppLang.tr;
    return switch (this) {
      fajr => t.prayerFajr,
      sunrise => t.prayerSunrise,
      dhuhr => t.prayerDhuhr,
      asr => t.prayerAsr,
      maghrib => t.prayerMaghrib,
      isha => t.prayerIsha,
    };
  }

  /// The five obligatory prayers, in order (no sunrise).
  static const obligatory = [fajr, dhuhr, asr, maghrib, isha];
}

class PrayerTime {
  const PrayerTime(this.prayer, this.time);

  final Prayer prayer;
  final DateTime time;

  String get name => prayer.label;
}

class PrayerController extends ChangeNotifier {
  PrayerController(this._prefs) {
    _lat = _prefs.getDouble('p.lat') ?? 21.4225;
    _lng = _prefs.getDouble('p.lng') ?? 39.8262;
    _hasLocation = _prefs.containsKey('p.lat');
    _findCity();
  }

  final SharedPreferences _prefs;

  late double _lat;
  late double _lng;
  late bool _hasLocation;
  Future<LocationProblem?>? _request;
  CityMatch? _city;

  bool get hasLocation => _hasLocation;
  bool get locating => _request != null;

  /// Whether [placeName] names a real city near the user.
  bool get hasCity => _hasLocation && _city != null;

  /// Where the prayer times are calculated for.
  String get placeName {
    final t = AppLang.tr;
    if (!_hasLocation) return t.placeDefault;
    final city = _city;
    if (city == null) return t.placeUnknown;
    return city.near ? t.placeNear(city.name) : city.name;
  }

  Future<void> _findCity() async {
    if (!_hasLocation) return;
    try {
      _city = (await CityFinder.load()).find(_lat, _lng);
      notifyListeners();
    } catch (_) {
      // The times are right without a name.
    }
  }

  PrayerTimes _timesFor(DateTime day) {
    return PrayerTimes(
      date: day,
      coordinates: Coordinates(_lat, _lng),
      calculationParameters: CalculationMethodParameters.ummAlQura(),
    );
  }

  List<PrayerTime> today() => timesFor(DateTime.now());

  List<PrayerTime> timesFor(DateTime day) {
    final t = _timesFor(day);
    return [
      PrayerTime(Prayer.fajr, t.fajr.toLocal()),
      PrayerTime(Prayer.sunrise, t.sunrise.toLocal()),
      PrayerTime(Prayer.dhuhr, t.dhuhr.toLocal()),
      PrayerTime(Prayer.asr, t.asr.toLocal()),
      PrayerTime(Prayer.maghrib, t.maghrib.toLocal()),
      PrayerTime(Prayer.isha, t.isha.toLocal()),
    ];
  }

  DateTime fajr(DateTime day) => _timesFor(day).fajr.toLocal();
  DateTime maghrib(DateTime day) => _timesFor(day).maghrib.toLocal();
  DateTime asr(DateTime day) => _timesFor(day).asr.toLocal();

  /// Moves the times to where the user is. Null when it worked. A second call
  /// while the first is still running shares its result.
  Future<LocationProblem?> locate() {
    final running = _request;
    if (running != null) return running;
    final request = _locate().whenComplete(() {
      _request = null;
      notifyListeners();
    });
    _request = request;
    notifyListeners();
    return request;
  }

  Future<LocationProblem?> _locate() async {
    try {
      final pos = await readPosition();
      _lat = pos.latitude;
      _lng = pos.longitude;
      _hasLocation = true;
      // The old name must not stay beside the new times.
      _city = null;
      await _prefs.setDouble('p.lat', _lat);
      await _prefs.setDouble('p.lng', _lng);
      await _findCity();
      return null;
    } on LocationException catch (e) {
      return e.problem;
    } catch (_) {
      return LocationProblem.failed;
    }
  }
}
