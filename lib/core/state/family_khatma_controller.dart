import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/family_link.dart';

class FamilyJuz {
  const FamilyJuz({required this.reader, this.done = false});

  /// Empty means the owner of this phone.
  final String reader;
  final bool done;
}

class FamilyKhatma {
  FamilyKhatma({required this.id, required this.dedication, required this.organizer, Map<int, FamilyJuz>? juz})
    : juz = juz ?? {};

  final String id;
  final String dedication;

  /// The organizer sees all thirty juz; a member only has their own share.
  final bool organizer;
  final Map<int, FamilyJuz> juz;

  int get doneCount => juz.values.where((j) => j.done).length;
  int get total => organizer ? 30 : juz.length;
  bool get isFinished => total > 0 && doneCount == total;

  Set<int> juzOf(String reader) => {
    for (final e in juz.entries)
      if (e.value.reader == reader) e.key,
  };

  Map<String, dynamic> toJson() => {
    'id': id,
    'dedication': dedication,
    'organizer': organizer,
    'juz': {
      for (final e in juz.entries) '${e.key}': {'reader': e.value.reader, 'done': e.value.done},
    },
  };

  static FamilyKhatma fromJson(Map<String, dynamic> m) => FamilyKhatma(
    id: m['id'] as String,
    dedication: m['dedication'] as String,
    organizer: m['organizer'] as bool,
    juz: {
      for (final e in (m['juz'] as Map<String, dynamic>).entries)
        int.parse(e.key): FamilyJuz(
          reader: (e.value as Map)['reader'] as String,
          done: (e.value as Map)['done'] as bool,
        ),
    },
  );
}

enum FamilyLinkResult { joined, marked, unknownKhatma, ownInvite }

/// Khatmas shared between family members, kept on this phone only.
class FamilyKhatmaController extends ChangeNotifier {
  FamilyKhatmaController(this._prefs) {
    final saved = _prefs.getString(_key);
    if (saved != null) {
      _khatmas.addAll((jsonDecode(saved) as List).map((m) => FamilyKhatma.fromJson(m as Map<String, dynamic>)));
    }
  }

  static const _key = 'family.khatmas';

  final SharedPreferences _prefs;
  final List<FamilyKhatma> _khatmas = [];

  List<FamilyKhatma> get khatmas => List.unmodifiable(_khatmas);

  FamilyKhatma? byId(String id) => _khatmas.where((k) => k.id == id).firstOrNull;

  FamilyKhatma create(String dedication) {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    final khatma = FamilyKhatma(
      id: List.generate(10, (_) => chars[random.nextInt(chars.length)]).join(),
      dedication: FamilyLink.cleanName(dedication),
      organizer: true,
    );
    _khatmas.insert(0, khatma);
    _save();
    return khatma;
  }

  void assign(FamilyKhatma khatma, Set<int> juz, String reader) {
    for (final j in juz) {
      khatma.juz[j] = FamilyJuz(reader: FamilyLink.cleanName(reader));
    }
    _save();
  }

  void unassign(FamilyKhatma khatma, int juz) {
    khatma.juz.remove(juz);
    _save();
  }

  void setDone(FamilyKhatma khatma, int juz, bool done) {
    final current = khatma.juz[juz];
    if (current == null) return;
    khatma.juz[juz] = FamilyJuz(reader: current.reader, done: done);
    _save();
  }

  void delete(FamilyKhatma khatma) {
    _khatmas.remove(khatma);
    _save();
  }

  FamilyLink inviteFor(FamilyKhatma khatma, String reader) => FamilyLink(
    kind: FamilyLinkKind.invite,
    khatmaId: khatma.id,
    juz: khatma.juzOf(reader),
    dedication: khatma.dedication,
    reader: reader,
  );

  /// Tells the organizer which of this member's juz are done.
  FamilyLink doneLink(FamilyKhatma khatma) => FamilyLink(
    kind: FamilyLinkKind.done,
    khatmaId: khatma.id,
    juz: {
      for (final e in khatma.juz.entries)
        if (e.value.done) e.key,
    },
    dedication: khatma.dedication,
  );

  FamilyLinkResult open(FamilyLink link) {
    final existing = byId(link.khatmaId);
    if (link.kind == FamilyLinkKind.done) {
      if (existing == null || !existing.organizer) return FamilyLinkResult.unknownKhatma;
      for (final j in link.juz) {
        final entry = existing.juz[j];
        if (entry != null) existing.juz[j] = FamilyJuz(reader: entry.reader, done: true);
      }
      _save();
      return FamilyLinkResult.marked;
    }
    if (existing != null && existing.organizer) return FamilyLinkResult.ownInvite;
    final khatma = existing ?? FamilyKhatma(id: link.khatmaId, dedication: link.dedication, organizer: false);
    if (existing == null) _khatmas.insert(0, khatma);
    for (final j in link.juz) {
      khatma.juz.putIfAbsent(j, () => const FamilyJuz(reader: ''));
    }
    _save();
    return FamilyLinkResult.joined;
  }

  void _save() {
    _prefs.setString(_key, jsonEncode(_khatmas.map((k) => k.toJson()).toList()));
    notifyListeners();
  }
}
