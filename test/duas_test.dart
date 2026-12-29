import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_l10n.dart';

/// The bare words, without vowels, marks and forms of alef.
Set<String> _words(String text) => text
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .split(RegExp(r'[^ء-ي]+'))
    .where((w) => w.isNotEmpty && w != 'اللهم')
    .toSet();

void main() {
  tearDown(() => AppLang.locale = const Locale('ar'));

  test('duas inside a verse start at their first word', () {
    for (final (surah, verse, skip, start) in [
      (2, 127, 7, 'ربنا تقبل'),
      (3, 38, 6, 'رب هب'),
      (7, 126, 11, 'ربنا افرغ'),
      (9, 129, 3, 'حسبي الله'),
      (17, 24, 7, 'رب ارحمهما'),
      (20, 25, 1, 'رب اشرح'),
      (27, 19, 5, 'رب اوزعني'),
      (28, 24, 7, 'رب اني'),
      (66, 8, 36, 'ربنا اتمم'),
    ]) {
      final text = quranFrom(surah, verse, skip);
      expect(_words(text).take(2).join(' '), start);
      final known = adhkarCategories.expand((c) => c.items).where((d) => d.text.startsWith(text));
      expect(known, hasLength(1), reason: start);
    }
  });

  test('no dua is repeated, not even inside a longer one', () {
    // Evening repeats morning on purpose; short tasbih words are parts of many.
    final all = [
      for (final c in adhkarCategories)
        if (c.id != 'evening')
          for (final d in c.items)
            // Its words are also the start of a longer morning dhikr.
            if (d.note != 'تمام المائة') (c.id, d, _words(d.text)),
    ].where((e) => e.$3.length > 3).toList();
    final repeats = <String>[];
    for (var i = 0; i < all.length; i++) {
      for (var j = i + 1; j < all.length; j++) {
        final (a, b) = (all[i], all[j]);
        final small = a.$3.length < b.$3.length ? a : b;
        final common = a.$3.intersection(b.$3).length / small.$3.length;
        if (common > 0.8) repeats.add('${a.$1}: ${a.$2.text}\n${b.$1}: ${b.$2.text}');
      }
    }
    // Two separate hadith: the long one of Ibn Majah also asks for Paradise.
    repeats.removeWhere((r) => r.contains('مَا عَاذَ بِهِ عَبْدُكَ') && r.contains('الْجَنَّةَ، وَأَعُوذُ'));
    expect(repeats, isEmpty);
  });

  test('general duas come last and are never the dua of the day', () {
    for (final c in adhkarCategories) {
      final first = c.items.indexWhere((d) => d.isGeneral);
      if (first >= 0) expect(c.items.skip(first).every((d) => d.isGeneral), isTrue, reason: c.id);
    }
    expect(dailyDuaPool.where((d) => d.isGeneral), isEmpty);
    expect(dailyDuaPool.length, greaterThan(30));
  });

  test('titles, sources and notes are translated', () {
    final arabic = {
      for (final c in adhkarCategories)
        for (final d in c.items) d: (d.localizedSource, d.localizedNote),
    };
    for (final code in ['en', 'ur']) {
      AppLang.locale = Locale(code);
      for (final c in adhkarCategories) {
        expect(c.localizedTitle(AppLang.tr), isNot(c.title), reason: c.id);
        for (final d in c.items) {
          expect(d.localizedSource, isNot(arabic[d]!.$1), reason: d.source);
          if (d.note != null) expect(d.localizedNote, isNot(arabic[d]!.$2), reason: d.note);
        }
      }
    }
  });

  test('the list of all duas holds each one once, under its own section', () {
    final duas = [
      for (final c in adhkarCategories)
        if (c.group != AdhkarGroup.daily) ...c.items,
    ];
    expect(allDuas.items, duas);
    expect(allDuas.items.map((d) => d.text).toSet(), hasLength(duas.length));
    expect(allDuas.sections.map((c) => c.id), containsAll(['forgiveness', 'quranic', 'prophetic', 'deceased']));
    for (final code in ['en', 'ur']) {
      AppLang.locale = Locale(code);
      expect(allDuas.localizedTitle(AppLang.tr), isNot(allDuas.title));
    }
  });
}
