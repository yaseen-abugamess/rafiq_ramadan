import 'package:quran/quran.dart' as q;

import '../utils/arabic.dart';

class Surah {
  const Surah({required this.number, required this.versesCount, required this.isMakki, required this.startPage});

  final int number;
  final int versesCount;
  final bool isMakki;
  final int startPage;

  /// In the app's language: Arabic, or an English transliteration.
  String get name => QuranRepository.surahName(number);
}

class PageSegment {
  const PageSegment({required this.surah, required this.start, required this.end});

  final int surah;
  final int start;
  final int end;

  bool get startsSurah => start == 1;
}

class AyahRef {
  const AyahRef(this.surah, this.verse);

  final int surah;
  final int verse;

  int get page => QuranRepository.pageOf(surah, verse);

  /// The verse after this one; the end of the Quran wraps to its beginning.
  AyahRef get next {
    if (verse < QuranRepository.surahs[surah - 1].versesCount) return AyahRef(surah, verse + 1);
    return surah < 114 ? AyahRef(surah + 1, 1) : const AyahRef(1, 1);
  }

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.verse == verse;

  @override
  int get hashCode => Object.hash(surah, verse);
}

class QuranRepository {
  QuranRepository._();

  static const totalPages = q.totalPagesCount;
  static final basmala = q.getVerse(1, 1);

  static final List<Surah> surahs = List.generate(q.totalSurahCount, (i) {
    final n = i + 1;
    return Surah(
      number: n,
      versesCount: q.getVerseCount(n),
      isMakki: q.getPlaceOfRevelation(n) == 'Makkah',
      startPage: q.getPageNumber(n, 1),
    );
  });

  static final List<int> juzStartPages = _buildJuzStartPages();

  static List<int> _buildJuzStartPages() {
    final starts = <int>[];
    var current = 0;
    for (var p = 1; p <= totalPages; p++) {
      final first = segments(p).first;
      final juz = q.getJuzNumber(first.surah, first.start);
      if (juz != current) {
        starts.add(p);
        current = juz;
      }
    }
    return starts;
  }

  static List<PageSegment> segments(int page) {
    return q.getPageData(page).map((e) {
      final m = e as Map;
      return PageSegment(
        surah: m['surah'] as int,
        start: m['start'] as int,
        end: m['end'] as int,
      );
    }).toList();
  }

  static String verse(int surah, int verse) {
    final text = q.getVerse(surah, verse);
    if (surah != 1 && verse == 1 && text.startsWith(basmala)) {
      return text.substring(basmala.length).trim();
    }
    return text;
  }

  static String verseEnd(int verse) => q.getVerseEndSymbol(verse);

  static String surahName(int surah) => AppLang.isEnglish ? q.getSurahName(surah) : q.getSurahNameArabic(surah);

  static String surahNameArabic(int surah) => q.getSurahNameArabic(surah);

  static int pageOf(int surah, int verse) => q.getPageNumber(surah, verse);

  static int juzOfPage(int page) {
    final first = segments(page).first;
    return q.getJuzNumber(first.surah, first.start);
  }

  static String pageTitle(int page) => surahName(segments(page).first.surah);

  static bool showBasmala(int surah) => surah != 1 && surah != 9;
}
