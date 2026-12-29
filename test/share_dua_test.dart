import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_l10n.dart';
import 'package:rafiq_ramadan/features/duas/view/share_dua_view.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';

/// Set to a folder to look at the pictures: SHARE_DUA_OUT=/tmp/duas flutter test test/share_dua_test.dart
final _out = Platform.environment['SHARE_DUA_OUT'];

void main() {
  setUpAll(() async {
    for (final (family, files) in [
      ('AmiriQuran', ['AmiriQuran-Regular']),
      ('IBMPlexSansArabic', ['IBMPlexSansArabic-Regular', 'IBMPlexSansArabic-SemiBold']),
    ]) {
      final loader = FontLoader(family);
      for (final f in files) {
        loader.addFont(File('assets/fonts/$f.ttf').readAsBytes().then(ByteData.sublistView));
      }
      await loader.load();
    }
  });
  tearDown(() => AppLang.locale = const Locale('ar'));

  Widget app(Widget home, [String lang = 'ar']) => MaterialApp(
    theme: ThemeData(fontFamily: 'IBMPlexSansArabic'),
    locale: Locale(lang),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );

  final duas = {
    for (final c in adhkarCategories)
      for (final d in c.items) d.text: d,
  }.values.toList();

  testWidgets('every dua fits whole in both shapes, with its source', (tester) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final own = Dhikr(text: 'اللهم اغفر لي ولوالدي وللمسلمين ' * 62, source: '');
    for (final shape in DuaPictureShape.values) {
      final sizes = <(double, int)>[];
      for (final d in [...duas, own]) {
        await tester.pumpWidget(
          app(
            Material(
              child: Center(
                child: DuaPicture(text: d.text, source: d.localizedSource, shape: shape, style: DuaPictureStyle.green),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull, reason: d.text);
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(d.text), matching: find.byType(RichText)),
        );
        final room = tester.getRect(find.ancestor(of: find.text(d.text), matching: find.byType(LayoutBuilder)).first);
        expect(text.size.height, lessThanOrEqualTo(room.height + 0.1), reason: d.text);
        expect(text.didExceedMaxLines, isFalse);
        if (d.source.isNotEmpty) expect(find.text(d.localizedSource), findsOneWidget);
        if (d != own) sizes.add((text.text.style!.fontSize!, d.text.length));
      }
      sizes.sort((a, b) => a.$1.compareTo(b.$1));
      debugPrint('${shape.name}: ${sizes.length} duas, smallest letters ${sizes.take(6).toList()}');
      expect(sizes.first.$1, greaterThanOrEqualTo(shape == DuaPictureShape.status ? 12 : 7));
    }
  });

  for (final lang in ['ar', 'en', 'ur']) {
    testWidgets('the share screen fits a small phone with large text ($lang)', (tester) async {
      AppLang.locale = Locale(lang);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final dua = quranicDuas.first;
      await tester.pumpWidget(app(ShareDuaView(text: dua.text, source: dua.localizedSource), lang));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      DuaPicture picture() => tester.widget(find.byType(DuaPicture));
      expect((picture().shape, picture().style), (DuaPictureShape.status, DuaPictureStyle.green));

      await tester.tap(find.text(AppLang.tr.pictureSquare));
      await tester.tap(find.byTooltip(AppLang.tr.pictureLight));
      await tester.pumpAndSettle();
      expect((picture().shape, picture().style), (DuaPictureShape.square, DuaPictureStyle.light));
      expect(tester.takeException(), isNull);
      expect(find.text(AppLang.tr.shareImage), findsOneWidget);
      expect(find.text(AppLang.tr.shareAsText), findsOneWidget);
    });
  }

  if (_out != null) {
    testWidgets('pictures to look at', (tester) async {
      tester.view.physicalSize = const Size(400, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final longest = duas.reduce((a, b) => a.text.length > b.text.length ? a : b);
      final general = duas.firstWhere((d) => d.isGeneral);
      for (final (name, d, shape, style) in [
        ('1', quranicDuas.first, DuaPictureShape.status, DuaPictureStyle.green),
        ('2', general, DuaPictureShape.status, DuaPictureStyle.night),
        ('3', longest, DuaPictureShape.status, DuaPictureStyle.light),
        ('4', propheticDuas.first, DuaPictureShape.square, DuaPictureStyle.light),
        ('5', longest, DuaPictureShape.square, DuaPictureStyle.green),
      ]) {
        final key = GlobalKey();
        await tester.pumpWidget(
          app(
            Material(
              child: Center(
                child: RepaintBoundary(
                  key: key,
                  child: DuaPicture(text: d.text, source: d.localizedSource, shape: shape, style: style),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          await File('$_out/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
        });
      }
    });
  }
}
