import 'package:adhan_dart/adhan_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrayerTime {
  const PrayerTime(this.name, this.time);

  final String name;
  final DateTime time;
}

class PrayerController extends ChangeNotifier {
  PrayerController(this._prefs) {
    _lat = _prefs.getDouble('p.lat') ?? 21.4225;
    _lng = _prefs.getDouble('p.lng') ?? 39.8262;
    _hasLocation = _prefs.containsKey('p.lat');
  }

  final SharedPreferences _prefs;

  late double _lat;
  late double _lng;
  late bool _hasLocation;
  bool _locating = false;

  bool get hasLocation => _hasLocation;
  bool get locating => _locating;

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
      PrayerTime('الفجر', t.fajr.toLocal()),
      PrayerTime('الشروق', t.sunrise.toLocal()),
      PrayerTime('الظهر', t.dhuhr.toLocal()),
      PrayerTime('العصر', t.asr.toLocal()),
      PrayerTime('المغرب', t.maghrib.toLocal()),
      PrayerTime('العشاء', t.isha.toLocal()),
    ];
  }

  DateTime fajr(DateTime day) => _timesFor(day).fajr.toLocal();
  DateTime maghrib(DateTime day) => _timesFor(day).maghrib.toLocal();
  DateTime asr(DateTime day) => _timesFor(day).asr.toLocal();

  PrayerTime nextPrayer() {
    final now = DateTime.now();
    for (final p in today()) {
      if (p.name != 'الشروق' && p.time.isAfter(now)) return p;
    }
    return PrayerTime('الفجر', fajr(now.add(const Duration(days: 1))));
  }

  Future<String?> locate() async {
    _locating = true;
    notifyListeners();
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return 'خدمة الموقع غير مفعّلة';
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return 'لم يتم السماح بالوصول للموقع';
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
      );
      _lat = pos.latitude;
      _lng = pos.longitude;
      _hasLocation = true;
      await _prefs.setDouble('p.lat', _lat);
      await _prefs.setDouble('p.lng', _lng);
      return null;
    } catch (_) {
      return 'تعذّر تحديد الموقع';
    } finally {
      _locating = false;
      notifyListeners();
    }
  }
}
