import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/state/tasbeeh_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late TasbeehController c;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    c = TasbeehController(prefs);
  });

  test('reaching the target resets the count and adds a round', () {
    c.setTarget(33);
    for (var i = 0; i < 32; i++) {
      expect(c.tap(), TasbeehEvent.tick);
    }
    expect(c.tap(), TasbeehEvent.round);
    expect(c.count, 0);
    expect(c.rounds, 1);
    c.tap();
    expect(c.total, 34);
    expect(c.today, 34);
  });

  test('open count only marks milestones', () {
    c.setTarget(0);
    final events = [for (var i = 0; i < 100; i++) c.tap()];
    expect(events.last, TasbeehEvent.milestone);
    expect(c.count, 100);
    expect(c.rounds, 0);
  });

  test('after-prayer sequence walks 33/33/33/1 then finishes', () {
    c.select(0);
    final events = [for (var i = 0; i < 100; i++) c.tap()];
    expect(events.where((e) => e == TasbeehEvent.round).length, 3);
    expect(events.last, TasbeehEvent.sequenceDone);
    expect(c.step, 0);
    expect(c.rounds, 1);
  });

  test('undo steps back across a round', () {
    c.setTarget(33);
    for (var i = 0; i < 33; i++) {
      c.tap();
    }
    c.undo();
    expect(c.count, 32);
    expect(c.rounds, 0);
    expect(c.today, 32);
  });

  test('progress survives a restart', () {
    c.setTarget(100);
    for (var i = 0; i < 5; i++) {
      c.tap();
    }
    final again = TasbeehController(prefs);
    expect(again.count, 5);
    expect(again.selectedTarget, 100);
  });
}
