import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/wird_listening.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late KhatmaController khatma;

  Future<void> begin({int days = 302, int count = 1}) async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    khatma = KhatmaController(prefs);
    await khatma.start(KhatmaPlan(count: count, days: days, startDate: dateOnly(DateTime.now())));
  }

  test('pages count once all their verses are heard, until the wird ends', () async {
    await begin();
    expect(khatma.todayTarget, 2);
    final wird = WirdListening(khatma);
    expect(wird.start, const AyahRef(1, 1));
    expect(wird.end, const AyahRef(2, 5));
    for (var v = 1; v <= 6; v++) {
      expect(wird.heard(AyahRef(1, v)), isFalse);
    }
    expect(khatma.progress, 0);
    wird.heard(const AyahRef(1, 7));
    expect(khatma.progress, 1);
    expect(khatma.listenedToday, 1);
    for (var v = 1; v <= 4; v++) {
      wird.heard(AyahRef(2, v));
    }
    expect(wird.heard(const AyahRef(2, 5)), isTrue);
    expect(khatma.todayRatio, 1);
    expect(khatma.listenedToday, 2);
  });

  test('a skipped verse does not complete its page', () async {
    await begin();
    final wird = WirdListening(khatma);
    for (final v in [1, 2, 4, 5, 6, 7]) {
      wird.heard(AyahRef(1, v));
    }
    expect(khatma.progress, 0);
    for (var v = 3; v <= 7; v++) {
      wird.heard(AyahRef(1, v));
    }
    expect(khatma.progress, 1);
  });

  test('listening resumes at the verse where it stopped, even after a restart', () async {
    await begin();
    final wird = WirdListening(khatma);
    for (var v = 1; v <= 3; v++) {
      wird.heard(AyahRef(1, v));
    }
    final again = WirdListening(KhatmaController(prefs));
    expect(again.start, const AyahRef(1, 4));
  });

  test('after reading, the page last opened is played again but not counted twice', () async {
    await begin(days: 100);
    khatma.onPageRead(1);
    khatma.onPageRead(2);
    final wird = WirdListening(khatma);
    expect(wird.start, const AyahRef(2, 1));
    for (var v = 1; v <= 5; v++) {
      wird.heard(AyahRef(2, v));
    }
    expect(khatma.progress, 2);
    expect(khatma.listenedToday, 0);
    final last = QuranRepository.segments(3).last;
    for (var v = 6; v <= last.end; v++) {
      wird.heard(AyahRef(2, v));
    }
    expect(khatma.progress, 3);
    expect(khatma.listenedToday, 1);
  });

  test('the end of the Quran wraps to the next khatma', () {
    expect(const AyahRef(114, 6).next, const AyahRef(1, 1));
    expect(const AyahRef(1, 7).next, const AyahRef(2, 1));
  });
}
