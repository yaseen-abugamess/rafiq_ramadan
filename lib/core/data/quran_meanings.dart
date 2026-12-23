import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// One edition on QuranEnc.com. Its terms allow republishing when the text is
/// unchanged, the publisher, source and version are named, and it is kept up
/// to date: https://quranenc.com/en/home/about
class MeaningEdition {
  const MeaningEdition(this.key, this.title, this.version);

  final String key;

  /// As the publisher names it.
  final String title;

  /// The version when this was written; the live one replaces it.
  final String version;

  static const arabic = MeaningEdition('arabic_seraj', 'معاني الكلمات', '1.0.1');
  static const english = MeaningEdition('english_saheeh', 'English Translation - Noor International Center', '1.1.2');
  static const urdu = MeaningEdition('urdu_junagarhi', 'ترجمہ محمد جوناگڑھی', '1.1.3');

  static MeaningEdition of(String language) => switch (language) {
    'ar' => arabic,
    'ur' => urdu,
    _ => english,
  };
}

class VerseMeaning {
  const VerseMeaning(this.text, this.footnotes);

  final String text;
  final String footnotes;
}

class SurahMeanings {
  const SurahMeanings(this.version, this.verses);

  final String version;
  final Map<int, VerseMeaning> verses;
}

/// Verse meanings, fetched a surah at a time and kept on the device so that
/// they open without a connection. A copy older than [_maxAge] is renewed.
class QuranMeanings {
  QuranMeanings({http.Client? client, Future<Directory> Function()? directory})
    : _client = client ?? http.Client(),
      _directory = directory ?? _defaultDirectory;

  static const _maxAge = Duration(days: 30);
  static const _timeout = Duration(seconds: 25);
  static const _parallel = 4;

  final http.Client _client;
  final Future<Directory> Function() _directory;
  final Map<String, SurahMeanings> _memory = {};
  final Map<String, Future<String>> _versions = {};

  static Future<Directory> _defaultDirectory() async =>
      Directory('${(await getApplicationSupportDirectory()).path}/meanings');

  /// Throws when a surah is neither stored nor reachable.
  Future<Map<int, SurahMeanings>> load(MeaningEdition edition, Iterable<int> surahs) async {
    final queue = surahs.toSet().toList();
    final result = <int, SurahMeanings>{};
    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final surah = queue.removeAt(0);
        result[surah] = await _surah(edition, surah);
      }
    }

    await Future.wait([for (var i = 0; i < _parallel; i++) worker()], eagerError: true);
    return result;
  }

  Future<SurahMeanings> _surah(MeaningEdition edition, int surah) async {
    final id = '${edition.key}_$surah';
    final ready = _memory[id];
    if (ready != null) return ready;

    final file = File('${(await _directory()).path}/$id.json');
    SurahMeanings? stored;
    var fresh = false;
    if (await file.exists()) {
      try {
        stored = _decode(await file.readAsString());
        fresh = DateTime.now().difference(await file.lastModified()) < _maxAge;
      } catch (_) {
        // A damaged copy is fetched again.
      }
    }
    if (stored != null && fresh) return _memory[id] = stored;

    try {
      final response = await _client
          .get(Uri.https('quranenc.com', '/api/v1/translation/sura/${edition.key}/$surah'))
          .timeout(_timeout);
      if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}');
      final rows = (jsonDecode(utf8.decode(response.bodyBytes)) as Map)['result'] as List;
      if (rows.isEmpty) throw const FormatException('empty surah');
      final body = jsonEncode({
        'version': await (_versions[edition.key] ??= _version(edition)),
        'verses': {
          for (final r in rows.cast<Map>()) '${r['aya']}': [r['translation'] ?? '', r['footnotes'] ?? ''],
        },
      });
      final meanings = _decode(body);
      await file.parent.create(recursive: true);
      await file.writeAsString(body, flush: true);
      return _memory[id] = meanings;
    } catch (_) {
      if (stored != null) return stored;
      rethrow;
    }
  }

  /// The API lists no version for the Arabic edition, but every browse page shows it.
  Future<String> _version(MeaningEdition edition) async {
    try {
      final page = await _client.get(Uri.https('quranenc.com', '/ar/browse/${edition.key}/108')).timeout(_timeout);
      return RegExp(r'\bV(\d+\.\d+\.\d+)\b').firstMatch(utf8.decode(page.bodyBytes))?.group(1) ?? edition.version;
    } catch (_) {
      return edition.version;
    }
  }

  SurahMeanings _decode(String body) {
    final m = jsonDecode(body) as Map<String, dynamic>;
    return SurahMeanings(m['version'] as String, {
      for (final e in (m['verses'] as Map<String, dynamic>).entries)
        int.parse(e.key): VerseMeaning((e.value as List)[0] as String, (e.value as List)[1] as String),
    });
  }
}
