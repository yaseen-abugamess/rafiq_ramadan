import 'dart:math';

import 'package:flutter/services.dart';

import '../utils/arabic.dart';

class CityMatch {
  const CityMatch(this._names, {required this.near});

  /// English, Arabic, Urdu; later ones may be empty.
  final List<String> _names;

  /// The place is outside the city, not in it.
  final bool near;

  String get name {
    final [en, ar, ur] = _names;
    if (AppLang.isEnglish) return en;
    final arabic = ar.isEmpty ? en : ar;
    return AppLang.isArabic || ur.isEmpty ? arabic : ur;
  }
}

/// Names the city around a position from a list kept in the app, so the
/// position never leaves the device. The list comes from Wikidata (CC0).
class CityFinder {
  CityFinder._(this._lines);

  final List<String> _lines;

  static Future<CityFinder>? _loading;

  static Future<CityFinder> load() =>
      _loading ??= rootBundle.loadString('assets/data/cities.txt', cache: false).then(CityFinder.parse);

  /// One city a line: latitude|longitude|population in thousands|en|ar|ur.
  static CityFinder parse(String text) => CityFinder._(text.split('\n').where((l) => l.isNotEmpty).toList());

  /// Null when no listed city is within reach.
  CityMatch? find(double lat, double lng) {
    const maxKm = 80.0;
    List<String>? best;
    var bestScore = double.infinity;
    var bestNear = false;
    for (final line in _lines) {
      final f = line.split('|');
      final dLat = (double.parse(f[0]) - lat) * 111.2;
      if (dLat.abs() > maxKm) continue;
      final turn = (double.parse(f[1]) - lng + 540) % 360 - 180;
      final dLng = turn * 111.2 * cos(lat * pi / 180);
      final km = sqrt(dLat * dLat + dLng * dLng);
      if (km > maxKm) continue;
      // A large city reaches further than a small one: about 32 km for ten million people.
      final radius = sqrt(int.parse(f[2]) * 1000) / 100;
      final score = km / radius;
      if (score < bestScore) {
        bestScore = score;
        best = f.sublist(3, 6);
        bestNear = km > max(8, radius * 1.2);
      }
    }
    return best == null ? null : CityMatch(best, near: bestNear);
  }
}
