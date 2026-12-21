import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('quran repository', () {
    expect(QuranRepository.surahs.length, 114);
    expect(QuranRepository.juzStartPages.length, 30);
    expect(QuranRepository.juzStartPages.first, 1);
    expect(QuranRepository.verse(2, 1), 'الم');
    expect(QuranRepository.verse(1, 1), QuranRepository.basmala);
    expect(QuranRepository.verse(9, 1).startsWith('بَرَاءَةٌ'), isTrue);
  });

  test('khatma plan distributes and tracks pages', () async {
    SharedPreferences.setMockInitialValues({});
    final k = KhatmaController(await SharedPreferences.getInstance());
    await k.start(KhatmaPlan(count: 1, days: 30, startDate: dateOnly(DateTime.now())));

    expect(k.todayTarget, 21);
    expect(k.todayFromPage, 1);
    expect(k.todayToPage, 21);

    k.onPageRead(5);
    expect(k.progress, 0);
    k.onPageRead(1);
    k.onPageRead(2);
    expect(k.progress, 2);
    expect(k.nextPage, 3);

    k.markTodayDone();
    expect(k.progress, 21);
    expect(k.todayRatio, 1);
  });

  test('two khatmas wrap pages', () async {
    SharedPreferences.setMockInitialValues({});
    final k = KhatmaController(await SharedPreferences.getInstance());
    await k.start(KhatmaPlan(count: 2, days: 1, startDate: dateOnly(DateTime.now())));
    expect(k.todayTarget, 1208);
    expect(k.todayToPage, 604);
  });
}
