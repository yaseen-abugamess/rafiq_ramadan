import 'package:flutter/services.dart';

import 'quran_repository.dart';
import 'reciters.dart';

/// Where to find the audio of one verse: a whole file, or a part of a surah file.
class VerseAudio {
  const VerseAudio(this.uri) : start = 0, end = null, fileSize = null;
  const VerseAudio.part(this.uri, this.start, int this.end, int this.fileSize);

  final Uri uri;
  final int start;

  /// Exclusive; null for a whole file.
  final int? end;
  final int? fileSize;

  bool get isPart => end != null;
  int? get length => isPart ? end! - start : null;
}

/// The verse positions of the reciters whose audio is one file per surah.
/// Made by tool/reciters/build_verse_ranges.py, which describes the format.
class VerseRanges {
  VerseRanges._(this._data);

  /// The basmala comes from the opening of this surah: in surah 1 it follows the isti'adha.
  static const basmalaSurah = 112;

  static final Map<String, VerseRanges> _loaded = {};

  /// Position in the data of each surah's file size.
  static final List<int> _offsets = () {
    final offsets = <int>[];
    var at = 0;
    for (final surah in QuranRepository.surahs) {
      offsets.add(at);
      at += 4 + surah.versesCount * 8;
    }
    return offsets..add(at);
  }();

  final ByteData _data;

  static Future<void> load() async {
    for (final reciter in reciters) {
      final folder = reciter.surahFolder;
      if (folder == null || _loaded.containsKey(folder)) continue;
      final data = await rootBundle.load('assets/data/verses_${folder.replaceAll('-', '_')}.bin');
      assert(data.lengthInBytes == _offsets.last + 8);
      _loaded[folder] = VerseRanges._(data);
    }
  }

  static VerseRanges of(String folder) => _loaded[folder] ?? (throw StateError('VerseRanges.load() was not called'));

  int fileSize(int surah) => _data.getUint32(_offsets[surah - 1]);

  (int start, int end) verse(int surah, int verse) {
    final at = _offsets[surah - 1] + 4 + (verse - 1) * 8;
    return (_data.getUint32(at), _data.getUint32(at + 4));
  }

  (int start, int end) get basmala => (_data.getUint32(_offsets.last), _data.getUint32(_offsets.last + 4));

  /// Bytes taken by all the verses of a surah.
  int surahSize(int surah) {
    var total = 0;
    for (var v = 1; v <= QuranRepository.surahs[surah - 1].versesCount; v++) {
      final (start, end) = verse(surah, v);
      total += end - start;
    }
    return total;
  }
}
