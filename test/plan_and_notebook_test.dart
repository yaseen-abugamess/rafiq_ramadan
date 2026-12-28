import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/state/dua_notebook_controller.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  /// A plan that began [ago] days ago with [read] pages done before today.
  Future<KhatmaController> plan({int count = 1, int days = 30, required int ago, int read = 0}) async {
    final now = DateTime.now();
    SharedPreferences.setMockInitialValues({
      'k.start': DateTime(now.year, now.month, now.day - ago).toIso8601String(),
      'k.count': count,
      'k.days': days,
      'k.progress': read,
      'k.dayStartProgress': read,
      'k.dayStartDate': dateOnly(now).toIso8601String(),
    });
    return KhatmaController(await SharedPreferences.getInstance());
  }

  test('says nothing while the plan is on time or a little late', () async {
    expect((await plan(ago: 0)).needsAdjusting, isFalse);
    expect((await plan(ago: 10, read: 210)).missedPages, 0);
    expect((await plan(ago: 10, read: 190)).needsAdjusting, isFalse);
    expect((await plan(ago: -5)).needsAdjusting, isFalse);
  });

  test('keeping the end date makes the larger wird the usual one', () async {
    final k = await plan(ago: 10, read: 100);
    expect((k.missedPages, k.usualPace, k.todayTarget), (101, 21, 26));
    expect(k.needsAdjusting, isTrue);
    await k.acceptPace();
    expect((k.missedPages, k.usualPace, k.todayTarget, k.plan!.days), (0, 26, 26, 30));
    final again = KhatmaController(await SharedPreferences.getInstance());
    expect((again.needsAdjusting, again.usualPace), (false, 26));
  });

  test('adding days brings the wird back to its usual size', () async {
    final k = await plan(ago: 10, read: 100);
    expect(k.extraDays, 4);
    await k.addExtraDays();
    expect(k.plan!.days, 34);
    expect(k.todayTarget, 21);
    expect((k.missedPages, k.progress), (0, 100));
  });

  test('offers fewer khatmas only when they fit', () async {
    final k = await plan(count: 3, ago: 10, read: 100);
    expect(k.fewerKhatmas, 2);
    await k.reduceKhatmas();
    expect(k.plan!.count, 2);
    expect(k.todayTarget, lessThanOrEqualTo(61));
    expect((await plan(ago: 10, read: 100)).fewerKhatmas, isNull);
  });

  test('after its last day the plan keeps its usual wird', () async {
    final k = await plan(ago: 35, read: 300);
    expect((k.isOverdue, k.daysLeft, k.missedPages, k.todayTarget), (true, 0, 304, 21));
    await k.addExtraDays();
    expect((k.isOverdue, k.todayTarget), (false, 21));
    expect((await plan(ago: 35, read: 600)).todayTarget, 4);
  });

  test('a new plan forgets the adjustments of the old one', () async {
    final k = await plan(ago: 10, read: 100);
    await k.acceptPace();
    await k.start(KhatmaPlan(count: 1, days: 30, startDate: dateOnly(DateTime.now())));
    expect((k.usualPace, k.missedPages), (21, 0));
  });

  test('the notebook keeps duas and takes in the old text once', () async {
    SharedPreferences.setMockInitialValues({'l10.duas': ' والدي وأمي '});
    final prefs = await SharedPreferences.getInstance();
    final notebook = DuaNotebookController(prefs);
    await Future<void>.delayed(Duration.zero);
    expect(notebook.duas.single.text, 'والدي وأمي');
    expect(prefs.containsKey('l10.duas'), isFalse);

    const second = OwnDua(text: 'الشفاء', person: 'أمي');
    notebook.add(second);
    final index = notebook.remove(notebook.duas.last);
    expect(index, 1);
    notebook.replace(second, const OwnDua(text: 'العافية', person: 'أمي'));
    final again = DuaNotebookController(prefs);
    expect((again.duas.single.text, again.duas.single.person), ('العافية', 'أمي'));
  });

  test('the moments for dua', () {
    final fajr = DateTime(2027, 2, 10, 5, 30);
    final maghrib = DateTime(2027, 2, 10, 18, 0);
    DuaMoment? at(int h, int m, {bool fasting = true}) =>
        duaMomentAt(DateTime(2027, 2, 10, h, m), fajr: fajr, maghrib: maghrib, fasting: fasting);
    // The night is 11.5 hours, so its last third begins at 1:40.
    expect(at(1, 39), isNull);
    expect(at(1, 40), DuaMoment.lastThird);
    expect(at(5, 29, fasting: false), DuaMoment.lastThird);
    expect(at(5, 30), isNull);
    expect(at(17, 29), isNull);
    expect(at(17, 30), DuaMoment.iftar);
    expect(at(18, 29), DuaMoment.iftar);
    expect(at(18, 30), isNull);
    expect(at(18, 0, fasting: false), isNull);
  });
}
