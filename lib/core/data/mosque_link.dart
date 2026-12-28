import 'dart:convert';

import 'family_link.dart';

/// The iqama and Friday times of a mosque, sent from one worshipper to another.
/// As with [FamilyLink] there is no server: everything travels after the `#`.
class MosqueLink {
  const MosqueLink({required this.name, required this.iqama, this.friday});

  static const page = 'https://yaseen-abugamess.github.io/rafiq_ramadan/docs/mosque.html';
  static const maxIqama = 60;

  final String name;

  /// Minutes from adhan to iqama for the five prayers, from fajr to isha.
  final List<int> iqama;

  /// Minutes since midnight; null when Friday is called at the time of dhuhr.
  final int? friday;

  String get url => '$page#$payload';

  String get payload {
    final json = jsonEncode({'v': 1, if (name.isNotEmpty) 'n': name, 'i': iqama, if (friday != null) 'f': friday});
    return base64Url.encode(utf8.encode(json)).replaceAll('=', '');
  }

  static final _pattern = RegExp(r'(?:mosque\.html#|rafiqramadan://mosque/?#)([A-Za-z0-9_-]{20,600})');

  /// Whether [text] is meant to be a mosque link, valid or not.
  static bool matches(String text) => text.contains('mosque.html') || text.contains('rafiqramadan://mosque');

  /// Reads a link, or a whole message that contains one. Links come from other
  /// people, so anything malformed gives null.
  static MosqueLink? parse(String text) {
    final match = _pattern.firstMatch(text);
    if (match == null) return null;
    try {
      final data = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(match.group(1)!))));
      if (data is! Map || data['v'] != 1) return null;
      final iqama = (data['i'] as List).cast<int>().toList();
      if (iqama.length != 5 || iqama.any((m) => m < 1 || m > maxIqama)) return null;
      final friday = data['f'] as int?;
      if (friday != null && (friday < 0 || friday >= 24 * 60)) return null;
      return MosqueLink(name: FamilyLink.cleanName(data['n'] as String? ?? ''), iqama: iqama, friday: friday);
    } catch (_) {
      return null;
    }
  }
}
