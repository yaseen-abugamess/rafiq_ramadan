import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/family_link.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/state/family_khatma_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<FamilyKhatmaController> phone([Map<String, Object> saved = const {}]) async {
  SharedPreferences.setMockInitialValues(saved);
  return FamilyKhatmaController(await SharedPreferences.getInstance());
}

void main() {
  test('an invite reaches another phone and its completion comes back', () async {
    final organizer = await phone();
    final khatma = organizer.create('والدي رحمه الله');
    organizer.assign(khatma, {5, 6}, 'أحمد');
    organizer.assign(khatma, {7}, '');
    final message = 'نصيبك من الختمة\n${organizer.inviteFor(khatma, 'أحمد').url}\nوشكرًا';

    final member = await phone();
    final invite = FamilyLink.parse(message)!;
    expect(invite.dedication, 'والدي رحمه الله');
    expect(member.open(invite), FamilyLinkResult.joined);
    final share = member.byId(khatma.id)!;
    expect(share.organizer, isFalse);
    expect(share.juz.keys, {5, 6});

    member.setDone(share, 5, true);
    // Opening the invite again must not lose what is already done.
    member.open(invite);
    expect(share.juz[5]!.done, isTrue);

    final done = FamilyLink.parse(member.doneLink(share).url.replaceFirst(FamilyLink.page, 'rafiqramadan://family'))!;
    expect(organizer.open(done), FamilyLinkResult.marked);
    expect(khatma.juz[5]!.done, isTrue);
    expect(khatma.juz[5]!.reader, 'أحمد');
    expect(khatma.juz[6]!.done, isFalse);
    expect(khatma.doneCount, 1);
  });

  test('links that do not belong here change nothing', () async {
    final organizer = await phone();
    final khatma = organizer.create('');
    organizer.assign(khatma, {1}, 'سارة');
    expect(organizer.open(organizer.inviteFor(khatma, 'سارة')), FamilyLinkResult.ownInvite);
    final foreign = FamilyLink(kind: FamilyLinkKind.done, khatmaId: 'aaaaaaaaaa', juz: {1});
    expect(organizer.open(foreign), FamilyLinkResult.unknownKhatma);
    organizer.open(FamilyLink(kind: FamilyLinkKind.done, khatmaId: khatma.id, juz: {1, 2}));
    expect(khatma.juz.keys, {1}, reason: 'an unassigned juz is not marked by a link');
  });

  test('malformed links are rejected', () {
    FamilyLink link({String id = 'abcdefghij', Set<int> juz = const {1}}) =>
        FamilyLink(kind: FamilyLinkKind.invite, khatmaId: id, juz: juz);
    expect(FamilyLink.parse(link().url), isNotNull);
    expect(FamilyLink.parse(link(juz: {31}).url), isNull);
    expect(FamilyLink.parse(link(juz: {}).url), isNull);
    expect(FamilyLink.parse(link(id: '../x').url), isNull);
    expect(FamilyLink.parse('${FamilyLink.page}#${'A' * 40}'), isNull);
    expect(FamilyLink.parse('مرحبا'), isNull);
    expect(FamilyLink.cleanName('  ا\n ب ${'ج' * 90}').runes.length, FamilyLink.maxName);
  });

  test('khatmas survive a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = FamilyKhatmaController(prefs);
    final khatma = first.create('أمي');
    first.assign(khatma, {for (var j = 1; j <= 30; j++) j}, '');
    first.setDone(khatma, 30, true);
    final again = FamilyKhatmaController(prefs).khatmas.single;
    expect(again.dedication, 'أمي');
    expect(again.organizer, isTrue);
    expect(again.doneCount, 1);
    expect(again.juz.length, 30);
  });

  test('the web page lists the same juz pages as the app', () {
    final html = File('docs/join.html').readAsStringSync();
    expect(html, contains('const START = [${QuranRepository.juzStartPages.join(', ')}];'));
  });
}
