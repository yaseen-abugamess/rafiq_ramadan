import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rafiq_ramadan/core/data/quran_meanings.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/services/reminder_planner.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/last_ten_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/taraweeh_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:rafiq_ramadan/core/utils/ramadan_night.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> _prefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  final first = dateOnly(HijriDate.nextRamadanStart(0));
  DateTime at(int ramadanDay, int hour) => DateTime(first.year, first.month, first.day + ramadanDay - 1, hour);

  test('the night comes before its day', () {
    int night(int day, int hour) {
      final now = at(day, hour);
      return hijriNight(now, turnsAt: DateTime(now.year, now.month, now.day, 5), offset: 0).day;
    }

    expect(night(20, 21), 21);
    expect(night(21, 2), 21);
    expect(night(21, 12), 22);
    expect(hijriNight(at(0, 21), turnsAt: at(0, 5), offset: 0).isRamadan, isTrue);
    expect(hijriNight(at(0, 2), turnsAt: at(0, 5), offset: 0).isRamadan, isFalse);
  });

  test('the log keeps each night apart and survives a restart', () async {
    final prefs = await _prefs();
    LastTenController(prefs)
      ..toggle(1448, 21, NightDeed.qiyam)
      ..toggle(1448, 21, NightDeed.dua)
      ..toggle(1448, 21, NightDeed.dua)
      ..toggle(1448, 23, NightDeed.sadaqah)
      ..setDuas('والدي');
    final again = LastTenController(prefs);
    expect(again.deedsOf(1448, 21), {NightDeed.qiyam});
    expect(again.deedsOf(1448, 22), isEmpty);
    expect(again.deedsOf(1449, 21), isEmpty);
    expect(again.duas, 'والدي');
  });

  test('taraweeh carries on from the last night prayed', () async {
    final c = TaraweehController(await _prefs());
    expect(c.portion(1448, 3).juz, 3);

    c
      ..setJuz(1448, 3, 5)
      ..setDone(1448, 3, true);
    expect(c.portion(1448, 4).juz, 6);
    expect(c.portion(1448, 6).juz, 6, reason: 'missed nights do not skip pages');

    c
      ..setFrom(1448, 4, 110)
      ..setTo(1448, 4, 119)
      ..setDone(1448, 4, true);
    final next = c.portion(1448, 5);
    expect((next.from, next.to), (120, 129));

    c
      ..setTo(1448, 5, 604)
      ..setDone(1448, 5, true);
    expect(c.portion(1448, 6).juz, 1);
  });

  test('a portion never runs backwards or leaves the mushaf', () async {
    final c = TaraweehController(await _prefs())..setJuz(1448, 1, 1);
    c.setFrom(1448, 1, 300);
    expect((c.portion(1448, 1).from, c.portion(1448, 1).to), (300, 300));
    c.setTo(1448, 1, 0);
    expect((c.portion(1448, 1).from, c.portion(1448, 1).to), (1, 1));
  });

  test('the thirty juz cover every page once', () {
    var page = 1;
    for (var j = 1; j <= 30; j++) {
      final p = TaraweehPortion.ofJuz(j);
      expect(p.from, page);
      page = p.to + 1;
    }
    expect(page, QuranRepository.totalPages + 1);
  });

  test('the last ten reminder starts on the evening of the 20th day', () async {
    final prefs = await _prefs();
    final prayer = PrayerController(prefs);
    List<PlannedReminder> plan(DateTime now) => planReminders(
      now: now,
      settings: ReminderSettings(prefs)..setEnabled(true),
      prayer: prayer,
      khatma: KhatmaController(prefs),
      hijriOffset: 0,
    );
    final list = plan(at(18, 1));
    final nights = list.where((r) => r.type == Reminder.lastTen).toList();
    expect(dateOnly(nights.first.at), dateOnly(at(20, 1)));
    expect(list.map((r) => r.id).toSet().length, list.length);
    expect(plan(at(1, 1)).where((r) => r.type == Reminder.lastTen), isEmpty);
    // The last evening of the month belongs to Shawwal.
    final end = plan(at(27, 1)).where((r) => r.type == Reminder.lastTen);
    expect(end.every((r) => HijriDate.forDate(r.at.add(const Duration(days: 1)), 0).isRamadan), isTrue);
  });

  group('meanings', () {
    late Directory dir;
    late int calls;
    var online = true;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('meanings');
      calls = 0;
      online = true;
    });
    tearDown(() => dir.deleteSync(recursive: true));

    QuranMeanings make() => QuranMeanings(
      directory: () async => dir,
      client: MockClient((request) async {
        if (!online) throw const SocketException('offline');
        if (request.url.path.contains('browse')) return http.Response('<b>V2.0.3</b>', 200);
        calls++;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode({
              'result': [
                {'aya': '1', 'translation': 'الصَّمَدُ: السَّيِّدُ', 'footnotes': null},
              ],
            }),
          ),
          200,
        );
      }),
    );

    test('are fetched once, then open offline with their version', () async {
      final loaded = await make().load(MeaningEdition.arabic, [112, 112, 113]);
      expect(loaded.keys, {112, 113});
      expect(calls, 2);
      online = false;
      final stored = (await make().load(MeaningEdition.arabic, [112]))[112]!;
      expect(stored.verses[1]!.text, 'الصَّمَدُ: السَّيِّدُ');
      expect(stored.version, '2.0.3');
    });

    test('fail when never fetched, and an old copy is renewed or kept', () async {
      online = false;
      await expectLater(make().load(MeaningEdition.arabic, [112]), throwsA(anything));
      online = true;
      await make().load(MeaningEdition.arabic, [112]);
      final file = File('${dir.path}/arabic_seraj_112.json')
        ..setLastModifiedSync(DateTime.now().subtract(const Duration(days: 40)));
      online = false;
      expect(await make().load(MeaningEdition.arabic, [112]), isNotEmpty);
      online = true;
      await make().load(MeaningEdition.arabic, [112]);
      expect(calls, 2);
      expect(DateTime.now().difference(file.lastModifiedSync()).inDays, 0);
    });
  });
}
