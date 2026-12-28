import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OwnDua {
  const OwnDua({required this.text, this.person = ''});

  final String text;

  /// Who the dua is for; empty when no one is named.
  final String person;

  Map<String, dynamic> toJson() => {'text': text, if (person.isNotEmpty) 'person': person};

  static OwnDua fromJson(Map<String, dynamic> m) =>
      OwnDua(text: m['text'] as String, person: m['person'] as String? ?? '');
}

/// The user's own duas and the people they pray for. Kept on the device only.
class DuaNotebookController extends ChangeNotifier {
  DuaNotebookController(this._prefs) {
    final saved = _prefs.getString(_key);
    if (saved != null) {
      _duas.addAll((jsonDecode(saved) as List).map((m) => OwnDua.fromJson(m as Map<String, dynamic>)));
    }
    _bringOldText();
  }

  static const _key = 'duas.own';

  /// The single text box the last ten nights had before the notebook.
  static const _oldKey = 'l10.duas';

  final SharedPreferences _prefs;
  final List<OwnDua> _duas = [];

  List<OwnDua> get duas => List.unmodifiable(_duas);

  Future<void> _bringOldText() async {
    final old = _prefs.getString(_oldKey)?.trim();
    if (old == null) return;
    if (old.isNotEmpty && !_duas.any((d) => d.text == old)) {
      _duas.add(OwnDua(text: old));
      // The old text goes only once the new copy is stored.
      if (!await _store()) return;
    }
    await _prefs.remove(_oldKey);
  }

  void add(OwnDua dua) => insert(0, dua);

  void insert(int index, OwnDua dua) {
    _duas.insert(index.clamp(0, _duas.length), dua);
    _save();
  }

  void replace(OwnDua old, OwnDua dua) {
    final index = _duas.indexOf(old);
    if (index < 0) return;
    _duas[index] = dua;
    _save();
  }

  /// Where the dua was, so that the removal can be undone.
  int remove(OwnDua dua) {
    final index = _duas.indexOf(dua);
    if (index < 0) return 0;
    _duas.removeAt(index);
    _save();
    return index;
  }

  Future<bool> _store() => _prefs.setString(_key, jsonEncode([for (final d in _duas) d.toJson()]));

  void _save() {
    _store();
    notifyListeners();
  }
}

enum DuaMoment { iftar, lastThird }

/// The times when the Today page brings the notebook forward: the last third of
/// the night, and in Ramadan the half hour before maghrib and after it.
DuaMoment? duaMomentAt(DateTime now, {required DateTime fajr, required DateTime maghrib, required bool fasting}) {
  const around = Duration(minutes: 30);
  if (fasting && !now.isBefore(maghrib.subtract(around)) && now.isBefore(maghrib.add(around))) return DuaMoment.iftar;
  // Last night's maghrib is within a couple of minutes of today's.
  final night = fajr.difference(maghrib.subtract(const Duration(days: 1)));
  if (now.isBefore(fajr) && !now.isBefore(fajr.subtract(night ~/ 3))) return DuaMoment.lastThird;
  return null;
}
