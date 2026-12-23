import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum NightDeed { qiyam, quran, dua, istighfar, sadaqah }

/// What the user did on each of the last ten nights, and their own list of
/// duas. Kept on the device only.
class LastTenController extends ChangeNotifier {
  LastTenController(this._prefs);

  static const nights = [21, 22, 23, 24, 25, 26, 27, 28, 29, 30];

  final SharedPreferences _prefs;

  String _key(int year, int night) => 'l10.$year.$night';

  Set<NightDeed> deedsOf(int year, int night) {
    final names = _prefs.getStringList(_key(year, night)) ?? const [];
    return {
      for (final d in NightDeed.values)
        if (names.contains(d.name)) d,
    };
  }

  void toggle(int year, int night, NightDeed deed) {
    final deeds = deedsOf(year, night);
    if (!deeds.remove(deed)) deeds.add(deed);
    _prefs.setStringList(_key(year, night), [for (final d in deeds) d.name]);
    notifyListeners();
  }

  String get duas => _prefs.getString('l10.duas') ?? '';

  void setDuas(String text) => _prefs.setString('l10.duas', text);
}
