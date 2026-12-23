import 'dart:convert';

enum FamilyLinkKind { invite, done }

/// What one family member sends another about a shared khatma. There is no server:
/// the whole message travels inside the link, after the `#`, which browsers never
/// send to the website.
class FamilyLink {
  const FamilyLink({
    required this.kind,
    required this.khatmaId,
    required this.juz,
    this.dedication = '',
    this.reader = '',
  });

  static const page = 'https://yaseen-abugamess.github.io/rafiq_ramadan/docs/join.html';
  static const maxName = 40;

  final FamilyLinkKind kind;
  final String khatmaId;
  final Set<int> juz;
  final String dedication;
  final String reader;

  String get url => '$page#$payload';

  String get payload {
    final json = jsonEncode({
      'v': 1,
      't': kind.name,
      'k': khatmaId,
      'j': juz.toList()..sort(),
      if (dedication.isNotEmpty) 'd': dedication,
      if (reader.isNotEmpty) 'r': reader,
    });
    return base64Url.encode(utf8.encode(json)).replaceAll('=', '');
  }

  /// Reads a link, or a whole message that contains one. Links come from other
  /// people, so anything malformed gives null.
  static FamilyLink? parse(String text) {
    final match = RegExp(r'(?:join\.html#|rafiqramadan://family/?#)([A-Za-z0-9_-]{20,1200})').firstMatch(text);
    if (match == null) return null;
    try {
      final data = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(match.group(1)!))));
      if (data is! Map || data['v'] != 1) return null;
      final id = data['k'];
      final juz = {...(data['j'] as List).cast<int>()};
      if (id is! String || !RegExp(r'^[a-z0-9]{10}$').hasMatch(id)) return null;
      if (juz.isEmpty || juz.any((j) => j < 1 || j > 30)) return null;
      return FamilyLink(
        kind: FamilyLinkKind.values.byName(data['t'] as String),
        khatmaId: id,
        juz: juz,
        dedication: cleanName(data['d'] as String? ?? ''),
        reader: cleanName(data['r'] as String? ?? ''),
      );
    } catch (_) {
      return null;
    }
  }

  static String cleanName(String name) {
    final clean = name.replaceAll(RegExp(r'\s+'), ' ').trim();
    return clean.runes.length <= maxName ? clean : String.fromCharCodes(clean.runes.take(maxName));
  }
}
