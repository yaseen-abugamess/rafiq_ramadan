import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_meanings.dart';
import '../data/quran_repository.dart';

class TaraweehPortion {
  const TaraweehPortion(this.from, this.to, {this.done = false});

  final int from;
  final int to;
  final bool done;

  int get pages => to - from + 1;

  /// The juz this portion covers exactly, if any.
  int? get juz {
    final i = QuranRepository.juzStartPages.indexOf(from);
    return i >= 0 && ofJuz(i + 1).to == to ? i + 1 : null;
  }

  static TaraweehPortion ofJuz(int juz) {
    final starts = QuranRepository.juzStartPages;
    return TaraweehPortion(starts[juz - 1], juz == 30 ? QuranRepository.totalPages : starts[juz] - 1);
  }
}

/// What the imam recites in taraweeh each night. Nothing here touches the
/// user's own khatma.
class TaraweehController extends ChangeNotifier {
  TaraweehController(this._prefs, {QuranMeanings? meanings}) : meanings = meanings ?? QuranMeanings();

  final SharedPreferences _prefs;
  final QuranMeanings meanings;

  String _key(int year, int night) => 'tr.$year.$night';

  TaraweehPortion? _saved(int year, int night) {
    final v = (_prefs.getStringList(_key(year, night)) ?? const []).map(int.tryParse).toList();
    if (v.length != 3 || v.contains(null)) return null;
    final (from, to) = (v[0]!, v[1]!);
    if (from < 1 || to > QuranRepository.totalPages || from > to) return null;
    return TaraweehPortion(from, to, done: v[2] == 1);
  }

  /// The chosen portion, or a suggestion that carries on from the last night
  /// prayed. With nothing recorded yet it is one juz a night.
  TaraweehPortion portion(int year, int night) {
    final saved = _saved(year, night);
    if (saved != null) return saved;
    for (var n = night - 1; n >= 1; n--) {
      final last = _saved(year, n);
      if (last == null || !last.done) continue;
      if (last.to == QuranRepository.totalPages) return TaraweehPortion.ofJuz(1);
      final juz = last.juz;
      if (juz != null) return TaraweehPortion.ofJuz(juz + 1);
      return TaraweehPortion(last.to + 1, (last.to + last.pages).clamp(1, QuranRepository.totalPages));
    }
    return TaraweehPortion.ofJuz(night.clamp(1, 30));
  }

  void _save(int year, int night, TaraweehPortion p) {
    _prefs.setStringList(_key(year, night), ['${p.from}', '${p.to}', p.done ? '1' : '0']);
    notifyListeners();
  }

  void setJuz(int year, int night, int juz) => _save(year, night, TaraweehPortion.ofJuz(juz));

  /// Moves one end; the other end follows when they would cross.
  void setFrom(int year, int night, int page) {
    final from = page.clamp(1, QuranRepository.totalPages);
    final to = portion(year, night).to;
    _save(year, night, TaraweehPortion(from, to < from ? from : to));
  }

  void setTo(int year, int night, int page) {
    final to = page.clamp(1, QuranRepository.totalPages);
    final from = portion(year, night).from;
    _save(year, night, TaraweehPortion(from > to ? to : from, to));
  }

  void setDone(int year, int night, bool done) {
    final p = portion(year, night);
    _save(year, night, TaraweehPortion(p.from, p.to, done: done));
  }
}
