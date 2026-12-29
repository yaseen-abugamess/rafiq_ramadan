import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:rafiq_ramadan/core/data/city_finder.dart';
import 'package:rafiq_ramadan/core/services/location_service.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/dua_notebook_controller.dart';
import 'package:rafiq_ramadan/core/state/family_khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/last_ten_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/recitation_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/settings_controller.dart';
import 'package:rafiq_ramadan/core/state/taraweeh_controller.dart';
import 'package:rafiq_ramadan/core/state/tasbeeh_controller.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_l10n.dart';
import 'package:rafiq_ramadan/features/adhkar/view/adhkar_view.dart';
import 'package:rafiq_ramadan/features/adhkar/view/dhikr_list_view.dart';
import 'package:rafiq_ramadan/features/today/view/location_update.dart';
import 'package:rafiq_ramadan/features/today/view/today_view.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

Position at(double lat, double lng, {Duration age = Duration.zero}) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime.now().subtract(age),
  accuracy: 1000,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: 0,
  headingAccuracy: 0,
  speed: 0,
  speedAccuracy: 0,
);

class FakeGeolocator extends GeolocatorPlatform {
  bool enabled = true;
  LocationPermission permission = LocationPermission.whileInUse;
  LocationPermission answer = LocationPermission.whileInUse;
  Position? last;

  /// One entry for each request; null never answers.
  List<Future<Position> Function()?> answers = [];
  final requests = <LocationSettings?>[];

  @override
  Future<bool> isLocationServiceEnabled() async => enabled;
  @override
  Future<LocationPermission> checkPermission() async => permission;
  @override
  Future<LocationPermission> requestPermission() async => answer;
  @override
  Future<Position?> getLastKnownPosition({bool forceLocationManager = false}) async => last;
  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) {
    requests.add(locationSettings);
    final next = answers.removeAt(0);
    final result = next == null ? Completer<Position>().future : next();
    final limit = locationSettings?.timeLimit;
    return limit == null ? result : result.timeout(limit);
  }
}

void main() {
  // Loaded outside the fake clocks, because it is kept from test to test.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await CityFinder.load();
  });

  late FakeGeolocator gps;
  tearDown(() => debugDefaultTargetPlatformOverride = null);
  setUp(() => GeolocatorPlatform.instance = gps = FakeGeolocator());

  Matcher failsWith(LocationProblem p) => throwsA(isA<LocationException>().having((e) => e.problem, 'problem', p));

  test('says what is wrong', () async {
    gps.enabled = false;
    await expectLater(readPosition(), failsWith(LocationProblem.serviceOff));
    gps
      ..enabled = true
      ..permission = LocationPermission.denied
      ..answer = LocationPermission.denied;
    await expectLater(readPosition(), failsWith(LocationProblem.denied));
    gps.answer = LocationPermission.deniedForever;
    await expectLater(readPosition(), failsWith(LocationProblem.blocked));
    expect(gps.requests, isEmpty);
  });

  test('an update reads the position anew, even after a recent one', () async {
    gps
      ..last = at(31.95, 35.93, age: const Duration(minutes: 1))
      ..answers = [() async => at(24.468, 39.611)];
    expect((await readPosition()).latitude, 24.468);
  });

  test('when Google location is declined, the phone itself is asked', () async {
    gps.answers = [() async => throw const LocationServiceDisabledException(), () async => at(21.4, 39.8)];
    expect((await readPosition()).latitude, 21.4);
    expect((gps.requests.last! as AndroidSettings).forceLocationManager, isTrue);
  });

  testWidgets('never waits for ever', (tester) async {
    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      debugDefaultTargetPlatformOverride = platform;
      gps.answers = [null, null];
      Object? error;
      readPosition().then<void>((_) {}, onError: (Object e) => error = e);
      await tester.pump(const Duration(seconds: 10));
      expect(error, isNull);
      await tester.pump(const Duration(seconds: 11));
      await tester.pump(const Duration(seconds: 16));
      await tester.pump();
      expect((error! as LocationException).problem, LocationProblem.failed);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a position from the last hours is better than nothing', (tester) async {
    gps
      ..answers = [null, null]
      ..last = at(30, 31, age: const Duration(hours: 2));
    Position? got;
    readPosition().then((p) => got = p);
    await tester.pump(const Duration(seconds: 21));
    await tester.pump(const Duration(seconds: 16));
    await tester.pump();
    expect(got?.latitude, 30);
  });

  for (final lang in ['ar', 'en', 'ur']) {
    testWidgets('loader, result and dua pages fit a small phone in $lang', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.runAsync(() async {
        final font = FontLoader(
          'IBMPlexSansArabic',
        )..addFont(File('assets/fonts/IBMPlexSansArabic-Regular.ttf').readAsBytes().then((b) => b.buffer.asByteData()));
        await font.load();
      });
      SharedPreferences.setMockInitialValues({'language': lang, 'p.lat': 21.42, 'p.lng': 39.82});
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsController(prefs);
      final downloads = AudioDownloadManager(prefs);
      final prayer = PrayerController(prefs);

      Future<void> show(Widget home) async {
        await tester.pumpWidget(
          AppScope(
            settings: settings,
            khatma: KhatmaController(prefs),
            family: FamilyKhatmaController(prefs),
            prayer: prayer,
            recitation: RecitationController(prefs, downloads),
            downloads: downloads,
            reminders: ReminderSettings(prefs),
            notifications: NotificationService(onTap: (_) {}),
            tasbeeh: TasbeehController(prefs),
            lastTen: LastTenController(prefs),
            taraweeh: TaraweehController(prefs),
            duas: DuaNotebookController(prefs),
            child: MaterialApp(
              key: UniqueKey(),
              theme: ThemeData(fontFamily: 'IBMPlexSansArabic'),
              locale: Locale(lang),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: home,
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      }

      final t = AppLang.tr;
      await show(const Scaffold(body: LocationButton()));

      final answer = Completer<Position>();
      gps.answers = [() => answer.future];
      await tester.tap(find.text(t.updateLocation));
      await tester.pump();
      expect(find.text(t.locating), findsOneWidget);
      expect(find.byType(LocatingSpinner), findsOneWidget);
      final second = prayer.locate();
      answer.complete(at(31.95, 35.93));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
      expect(await second, isNull);
      expect(gps.requests, hasLength(1), reason: 'a second tap shares the first request');
      await tester.pump();
      expect(find.text('${t.locationUpdated}: ${prayer.placeName}'), findsOneWidget);
      expect(prayer.placeName, isNot(t.placeUnknown));
      expect(prefs.getDouble('p.lat'), 31.95);

      gps.permission = LocationPermission.deniedForever;
      await tester.tap(find.text(t.updateLocation));
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(find.text(t.locationDenied), findsOneWidget);
      expect(find.text(t.openSettings), findsOneWidget);
      expect(prefs.getDouble('p.lat'), 31.95, reason: 'a failure keeps the saved place');
      expect(tester.takeException(), isNull);

      // The card on the first page shows the search, then the new city.
      final before = prayer.placeName;
      gps
        ..permission = LocationPermission.whileInUse
        ..answers = [() => Future.delayed(const Duration(seconds: 2), () => at(24.468, 39.611))];
      await show(Scaffold(body: TodayView(onOpenKhatma: () {})));
      await tester.tap(find.text(before));
      await tester.pump();
      expect(find.text(t.locating), findsOneWidget);
      expect(find.byType(LocatingSpinner), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump();
      await tester.pump();
      expect(prayer.placeName, isNot(before));
      expect(find.text(prayer.placeName), findsOneWidget);
      expect(find.byType(LocatingSpinner), findsNothing);
      expect(tester.takeException(), isNull);

      Future<void> scrollThrough() async {
        final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
        for (var i = 0; i < 60 && position.extentAfter > 0; i++) {
          await tester.drag(find.byType(ListView), const Offset(0, -500));
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      }

      await show(const AdhkarView());
      await scrollThrough();
      for (final c in [allDuas, ...adhkarCategories]) {
        await show(DhikrListView(category: c));
        if (c == allDuas) expect(find.text(c.sections.first.localizedTitle(AppLang.tr)), findsOneWidget);
        await scrollThrough();
      }
    });
  }
}
