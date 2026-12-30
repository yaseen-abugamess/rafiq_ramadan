// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data' show BytesBuilder;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/city_finder.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/dua_notebook_controller.dart';
import 'package:rafiq_ramadan/core/state/family_khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/last_ten_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_stage.dart';
import 'package:rafiq_ramadan/core/state/recitation_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/settings_controller.dart';
import 'package:rafiq_ramadan/core/state/taraweeh_controller.dart';
import 'package:rafiq_ramadan/core/state/tasbeeh_controller.dart';
import 'package:rafiq_ramadan/core/theme/app_colors.dart';
import 'package:rafiq_ramadan/core/theme/app_theme.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/data/themed_duas.dart';
import 'package:rafiq_ramadan/features/adhkar/view/dhikr_list_view.dart';
import 'package:rafiq_ramadan/features/duas/view/share_dua_view.dart';
import 'package:rafiq_ramadan/features/downloads/view/downloads_view.dart';
import 'package:rafiq_ramadan/features/family/view/family_khatma_view.dart';
import 'package:rafiq_ramadan/features/mushaf/view/mushaf_reader_view.dart';
import 'package:rafiq_ramadan/features/reminders/view/reminders_view.dart';
import 'package:rafiq_ramadan/features/shell/home_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rafiq_ramadan/l10n/app_localizations.dart';

const _phone = Size(393, 852);

/// Language of the set being rendered: 'ar' (the default store page), 'en' or 'ur'.
/// Tests run one after another, so each test sets it before rendering.
var _lang = 'ar';

/// Google Play images show an Android phone, and are saved without transparency.
var _android = false;

bool get _rtl => _lang != 'en';

/// Arabic sets go straight under store_assets/, the others in a folder per language.
String get _langDir => _lang == 'ar' ? '' : '$_lang/';

String _tr(Map<String, String> m) => m[_lang]!;

/// Slide headlines: label, title, subtitle.
const _copy = <String, Map<String, (String, String, String)>>{
  '01_today': {
    'ar': ('اليوم', 'رمضانك في شاشة واحدة', 'عدّ تنازلي للإفطار، ووِرد اليوم، ودعاء موثّق'),
    'en': ('Today', 'Your Ramadan on one screen', "Iftar countdown, today's wird and an authentic dua"),
    'ur': ('آج', 'آپ کا رمضان ایک اسکرین پر', 'افطار کی الٹی گنتی، آج کا ورد اور مستند دعا'),
  },
  '02_countdown': {
    'ar': ('عدّاد رمضان', 'رمضان يقترب', 'عدّ تنازلي لرمضان، وللأذان والإقامة في مدينتك'),
    'en': ('Ramadan countdown', 'Ramadan is near', 'Count down to Ramadan, and to the adhan and iqama in your city'),
    'ur': ('رمضان کی گنتی', 'رمضان قریب ہے', 'رمضان کی الٹی گنتی، اور آپ کے شہر میں اذان و اقامت کی بھی'),
  },
  '05_family': {
    'ar': ('ختمة العائلة', 'اختموا معًا', 'وزّعوا الأجزاء الثلاثين برابط أو رمز QR، بلا حسابات'),
    'en': ('Family khatma', 'Finish it together', 'Share out the 30 juz with a link or QR code, no accounts'),
    'ur': ('خاندانی ختم', 'مل کر ختم کریں', 'تیس پارے لنک یا QR کوڈ سے بانٹیں، بغیر اکاؤنٹ'),
  },
  '03_mushaf': {
    'ar': ('المصحف والتلاوة', 'تلاوة تتبعها عيناك', '١٤ قارئاً مع تظليل الآية وتقليب الصفحة تلقائياً'),
    'en': (
      'Quran & recitation',
      'Follow every verse',
      '14 reciters, with the verse highlighted and pages turning by themselves',
    ),
    'ur': ('قرآن اور تلاوت', 'ہر آیت کے ساتھ ساتھ', '14 قاری، آیت نمایاں اور صفحہ خود بخود پلٹتا ہے'),
  },
  '04_khatma': {
    'ar': ('ختمتي', 'ختمتك بخطة ذكية', 'إن فاتك يوم، نعيد توزيع الورد تلقائياً'),
    'en': ('My Khatma', 'A smart khatma plan', 'Miss a day and your wird is redistributed automatically'),
    'ur': ('میرا ختم', 'ختم کا سمارٹ منصوبہ', 'دن رہ جائے تو ورد خود بخود دوبارہ تقسیم ہو جاتا ہے'),
  },
  '07_adhkar': {
    'ar': ('الأذكار', 'أذكار بمصادرها', 'من القرآن والسنة الصحيحة، مع عدّاد لكل ذكر'),
    'en': ('Adhkar', 'Adhkar with their sources', 'From the Quran and authentic Sunnah, with a counter for each'),
    'ur': ('اذکار', 'حوالوں کے ساتھ اذکار', 'قرآن اور صحیح سنت سے، ہر ذکر کے لیے کاؤنٹر کے ساتھ'),
  },
  '06_reminders': {
    'ar': ('الأذان والإقامة', 'لا تفوتك الجماعة', 'تنبيه قبل الأذان وقبل الإقامة، بالمدة التي تختارها'),
    'en': ('Adhan & iqama', 'Be on time for prayer', 'Alerts before the adhan and the iqama, as early as you like'),
    'ur': ('اذان اور اقامت', 'جماعت نہ چھوٹے', 'اذان اور اقامت سے پہلے اطلاع، جتنی دیر پہلے آپ چاہیں'),
  },
  '09_offline': {
    'ar': ('بدون إنترنت', 'استمع في أي مكان', 'حمّل السور بصوت قارئك المفضّل'),
    'en': ('Offline', 'Listen anywhere', "Download surahs in your favourite reciter's voice"),
    'ur': ('آف لائن', 'کہیں بھی سنیں', 'اپنے پسندیدہ قاری کی آواز میں سورتیں ڈاؤن لوڈ کریں'),
  },
  '08_languages': {
    'ar': ('ثلاث لغات', 'بلغتك التي تفضّلها', 'العربية والإنجليزية والأردية، ويتبع لغة جهازك تلقائياً'),
    'en': (
      'Three languages',
      'In the language you prefer',
      'English, Arabic and Urdu, following your device automatically',
    ),
    'ur': ('تین زبانیں', 'اپنی پسند کی زبان میں', 'اردو، عربی اور انگریزی، آپ کی ڈیوائس کے مطابق'),
  },
};
const _font = 'IBMPlexSansArabic';
final _outDir = Directory('store_assets');

String get _flutterRoot {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null) return env;
  final exe = Platform.resolvedExecutable;
  return exe.substring(0, exe.indexOf('/bin/cache/'));
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final p in paths) {
    loader.addFont(File(p).readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
}

class _Env {
  _Env({
    required this.settings,
    required this.khatma,
    required this.family,
    required this.prayer,
    required this.recitation,
    required this.downloads,
    required this.reminders,
    required this.notifications,
    required this.tasbeeh,
    required this.lastTen,
    required this.taraweeh,
    required this.duas,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final FamilyKhatmaController family;
  final PrayerController prayer;
  final RecitationController recitation;
  final AudioDownloadManager downloads;
  final ReminderSettings reminders;
  final NotificationService notifications;
  final TasbeehController tasbeeh;
  final LastTenController lastTen;
  final TaraweehController taraweeh;
  final DuaNotebookController duas;

  Widget scope(Widget child) => AppScope(
    settings: settings,
    khatma: khatma,
    family: family,
    prayer: prayer,
    recitation: recitation,
    downloads: downloads,
    reminders: reminders,
    notifications: notifications,
    tasbeeh: tasbeeh,
    lastTen: lastTen,
    taraweeh: taraweeh,
    duas: duas,
    child: child,
  );
}

/// Places in the same time zone. The first one where the wanted stage is on now is used, so that
/// the countdown in the pictures does not depend on when they are made.
const _places = [(21.4225, 39.8262), (24.468, 39.611), (24.71, 46.67), (31.95, 35.93), (26.42, 50.09)];

Future<_Env> _makeEnv({String? lang, bool beforeRamadan = false}) async {
  final today = dateOnly(DateTime.now());
  final ramadanStart = dateOnly(HijriDate.nextRamadanStart(0));
  final inRamadan = HijriDate(0).isRamadan;
  final offset = beforeRamadan
      ? (inRamadan ? -45 : 0)
      : inRamadan
      ? 0
      : ramadanStart.difference(today).inDays + 11;

  SharedPreferences.setMockInitialValues({
    'language': lang ?? _lang,
    'hijriOffset': offset,
    'fontSize': 24.0,
    'lastPage': 28,
    'bookmarks': ['28', '50', '106', '282'],
    'p.lat': 21.4225,
    'p.lng': 39.8262,
    'n.enabled': true,
    'n.suhoorMinutes': 45,
    if (!beforeRamadan) 'k.start': today.subtract(const Duration(days: 11)).toIso8601String(),
    'k.count': 1,
    'k.days': 30,
    'k.dedication': _tr(const {'ar': 'والدي رحمه الله', 'en': 'my late father', 'ur': 'میرے مرحوم والد'}),
    'k.progress': 232,
    'k.dayStartProgress': 220,
    'k.dayStartDate': today.toIso8601String(),
    'audio.reciter': 'Alafasy_128kbps',
    'dl.completed': [
      for (final s in [1, 2, 3, 18, 36, 55, 56, 67, 112, 113, 114]) 'Alafasy_128kbps:$s',
    ],
  });
  final prefs = await SharedPreferences.getInstance();
  final root = await Directory.systemTemp.createTemp('shots');
  final reciterDir = Directory('${root.path}/Alafasy_128kbps')..createSync();
  final sizeFile = File('${reciterDir.path}/size.bin').openSync(mode: FileMode.write);
  sizeFile.setPositionSync(0);
  sizeFile.truncateSync(148 * 1048576 + 400000);
  sizeFile.closeSync();
  final downloads = AudioDownloadManager(prefs);
  await downloads.init(root: root);

  final settings = SettingsController(prefs);
  final reminders = ReminderSettings(prefs);
  final wanted = beforeRamadan ? {StageKind.iqama, StageKind.adhan} : {StageKind.iftar, StageKind.imsak};
  var place = _places.first;
  for (final p in _places) {
    await prefs.setDouble('p.lat', p.$1);
    await prefs.setDouble('p.lng', p.$2);
    final stage = prayerStages(
      now: DateTime.now(),
      prayer: PrayerController(prefs),
      reminders: reminders,
      hijriOffset: offset,
    ).first;
    if (wanted.contains(stage.kind)) {
      place = p;
      break;
    }
  }
  await prefs.setDouble('p.lat', place.$1);
  await prefs.setDouble('p.lng', place.$2);
  final prayer = PrayerController(prefs);
  // The city name is loaded from the bundled list.
  await CityFinder.load();
  await Future<void>.delayed(const Duration(milliseconds: 20));

  return _Env(
    settings: settings,
    khatma: KhatmaController(prefs),
    family: FamilyKhatmaController(prefs),
    prayer: prayer,
    recitation: RecitationController(prefs, downloads),
    downloads: downloads,
    reminders: reminders,
    notifications: NotificationService(onTap: (_) {}),
    tasbeeh: TasbeehController(prefs),
    lastTen: LastTenController(prefs),
    taraweeh: TaraweehController(prefs),
    duas: DuaNotebookController(prefs),
  );
}

Widget _app(_Env env, {required bool dark, required Widget home}) {
  return env.scope(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      locale: AppLang.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: const MediaQueryData(
          size: _phone,
          devicePixelRatio: 3,
          padding: EdgeInsets.only(top: 54, bottom: 34),
          viewPadding: EdgeInsets.only(top: 54, bottom: 34),
        ),
        child: child!,
      ),
      home: home,
    ),
  );
}

class _Scene {
  const _Scene({
    required this.file,
    required this.light,
    this.darkApp = false,
    this.beforeRamadan = false,
    this.iosOnly = false,
    required this.build,
    this.interact,
  });

  final String file;
  String get label => _copy[file]![_lang]!.$1;
  String get title => _copy[file]![_lang]!.$2;
  String get subtitle => _copy[file]![_lang]!.$3;
  final bool light;
  final bool darkApp;
  final bool beforeRamadan;

  /// Google Play takes at most eight screenshots.
  final bool iosOnly;
  final Widget Function(_Env env) build;
  final Future<void> Function(WidgetTester tester)? interact;
}

final _mushafScene = _scenes.firstWhere((s) => s.file == '03_mushaf');

final _scenes = <_Scene>[
  _Scene(file: '01_today', light: false, build: (_) => const HomeShell()),
  _Scene(file: '02_countdown', light: true, beforeRamadan: true, build: (_) => const HomeShell()),
  _Scene(
    file: '03_mushaf',
    light: true,
    darkApp: true,
    build: (env) {
      env.recitation.debugShow(const AyahRef(2, 183));
      return MushafReaderView(initialPage: QuranRepository.pageOf(2, 183));
    },
  ),
  _Scene(file: '04_khatma', light: false, build: (_) => const HomeShell(initialIndex: 3)),
  _Scene(
    file: '05_family',
    light: true,
    build: (env) {
      final khatma = env.family.create(
        _tr(const {'ar': 'جدتي رحمها الله', 'en': 'Grandmother', 'ur': 'دادی جان مرحومہ'}),
      );
      final names = switch (_lang) {
        'ar' => ['أحمد', 'فاطمة', 'يوسف', 'مريم'],
        'ur' => ['احمد', 'فاطمہ', 'یوسف', 'مریم'],
        _ => ['Ahmad', 'Fatimah', 'Yusuf', 'Maryam'],
      };
      for (final (i, name) in names.indexed) {
        env.family.assign(khatma, {for (var j = 1; j <= 6; j++) i * 6 + j}, name);
      }
      for (final j in [1, 2, 3, 4, 5, 7, 8, 9, 13, 14, 19]) {
        env.family.setDone(khatma, j, true);
      }
      return FamilyKhatmaDetailView(id: khatma.id);
    },
  ),
  _Scene(file: '06_reminders', light: false, build: (_) => const RemindersView()),
  _Scene(
    file: '07_adhkar',
    light: true,
    build: (_) => DhikrListView(category: adhkarCategories.first),
    interact: (tester) async {
      await tester.tap(
        find.textContaining(_tr(const {'ar': 'آية الكرسي', 'en': 'Ayat al-Kursi', 'ur': 'آیت الکرسی'})).first,
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(
        find
            .text(
              _tr(const {
                'ar': 'رواه أبو داود والترمذي',
                'en': 'Reported by Abu Dawud and al-Tirmidhi',
                'ur': 'روایت ابو داؤد و ترمذی',
              }),
            )
            .first,
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 400));
    },
  ),
  _Scene(file: '09_offline', light: true, iosOnly: true, build: (_) => const DownloadsView()),
];

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.color, required this.spacing, required this.stroke});

  final Color color;
  final double spacing;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final r = spacing * 0.32;
    for (var y = -spacing / 2; y < size.height + spacing; y += spacing) {
      final row = ((y + spacing / 2) / spacing).round();
      for (var x = row.isEven ? 0.0 : spacing / 2; x < size.width + spacing; x += spacing) {
        canvas.drawPath(_star(Offset(x, y), r), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Path _star(Offset c, double r) {
  final path = Path();
  for (final rot in [0.0, math.pi / 4]) {
    final side = r * math.sqrt2;
    final corners = [
      for (final p in [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)])
        Offset(
          c.dx + (p.dx * side / 2) * math.cos(rot) - (p.dy * side / 2) * math.sin(rot),
          c.dy + (p.dx * side / 2) * math.sin(rot) + (p.dy * side / 2) * math.cos(rot),
        ),
    ];
    path.addPolygon(corners, true);
  }
  return path;
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawPath(_starFilled(c, r), Paint()..color = AppColors.gold);
    canvas.drawPath(_starFilled(c, r * 0.86), Paint()..color = AppColors.primary);
    canvas.drawPath(_starFilled(c, r * 0.8), Paint()..color = AppColors.gold.withValues(alpha: 0.6));
    canvas.drawPath(_starFilled(c, r * 0.77), Paint()..color = AppColors.primary);
    final moonR = r * 0.4;
    final mc = Offset(c.dx - r * 0.04, c.dy);
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: mc, radius: moonR)));
    canvas.drawCircle(mc, moonR, Paint()..color = AppColors.cream);
    canvas.drawCircle(
      Offset(mc.dx + moonR * 0.38, mc.dy - moonR * 0.16),
      moonR * 0.84,
      Paint()..color = AppColors.primary,
    );
    canvas.restore();
  }

  Path _starFilled(Offset c, double r) {
    final a = Path()..addPolygon(_square(c, r, 0), true);
    final b = Path()..addPolygon(_square(c, r, math.pi / 4), true);
    return Path.combine(PathOperation.union, a, b);
  }

  List<Offset> _square(Offset c, double r, double rot) {
    final half = r * math.sqrt2 / 2;
    return [
      for (final p in [Offset(-1, -1), Offset(1, -1), Offset(1, 1), Offset(-1, 1)])
        Offset(
          c.dx + p.dx * half * math.cos(rot) - p.dy * half * math.sin(rot),
          c.dy + p.dx * half * math.sin(rot) + p.dy * half * math.cos(rot),
        ),
    ];
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Background extends StatelessWidget {
  const _Background({required this.light, required this.child});

  final bool light;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: light
            ? const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFBF7EF), Color(0xFFF3EAD6)],
              )
            : const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF2E5A4F), Color(0xFF1F3D36), Color(0xFF132A24)],
              ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StarPainter(
              color: AppColors.gold.withValues(alpha: light ? 0.13 : 0.09),
              spacing: size.width * 0.2,
              stroke: size.width * 0.0025,
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.75),
                radius: 0.9,
                colors: [
                  (light ? Colors.white : AppColors.gold).withValues(alpha: light ? 0.7 : 0.16),
                  (light ? Colors.white : AppColors.gold).withValues(alpha: 0),
                ],
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _PhoneFrame extends StatelessWidget {
  const _PhoneFrame({required this.width, required this.darkApp, required this.child});

  final double width;
  final bool darkApp;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenH = width * _phone.height / _phone.width;
    final bezel = width * 0.032;
    final statusColor = darkApp ? Colors.white : Colors.black;
    return Container(
      width: width + bezel * 2,
      height: screenH + bezel * 2,
      padding: EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF0A0D0C),
        borderRadius: BorderRadius.circular(width * (_android ? 0.115 : 0.155)),
        border: Border.all(color: const Color(0xFF4A504D), width: width * 0.006),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: width * 0.12,
            offset: Offset(0, width * 0.05),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * (_android ? 0.085 : 0.125)),
        child: FittedBox(
          child: SizedBox.fromSize(
            size: _phone,
            child: Stack(
              children: [
                Positioned.fill(child: child),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 54,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 34),
                      child: Row(
                        children: [
                          Text(
                            _android ? '9:30' : '9:41',
                            style: TextStyle(
                              fontFamily: _font,
                              color: statusColor,
                              fontSize: _android ? 15 : 17,
                              fontWeight: _android ? FontWeight.w500 : FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          if (_android) ...[
                            Icon(Icons.network_wifi, size: 17, color: statusColor),
                            const SizedBox(width: 3),
                            Icon(Icons.signal_cellular_4_bar, size: 16, color: statusColor),
                            const SizedBox(width: 3),
                            Icon(Icons.battery_full, size: 17, color: statusColor),
                          ] else ...[
                            Icon(Icons.signal_cellular_alt, size: 18, color: statusColor),
                            const SizedBox(width: 5),
                            Icon(Icons.wifi, size: 18, color: statusColor),
                            const SizedBox(width: 5),
                            RotatedBox(quarterTurns: 1, child: Icon(Icons.battery_full, size: 22, color: statusColor)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  // The punch-hole camera, or the Dynamic Island.
                  top: _android ? 14 : 11,
                  left: (_phone.width - (_android ? 26 : 124)) / 2,
                  child: Container(
                    width: _android ? 26 : 124,
                    height: _android ? 26 : 36,
                    decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(20)),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: (_phone.width - 134) / 2,
                  child: Container(
                    width: 134,
                    height: 5,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.scene, required this.width});

  final _Scene scene;
  final double width;

  @override
  Widget build(BuildContext context) {
    final titleColor = scene.light ? AppColors.primary : Colors.white;
    final subColor = scene.light ? AppColors.muted : Colors.white.withValues(alpha: 0.78);
    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: width * 0.035, vertical: width * 0.008),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: scene.light ? 0.18 : 0.2),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: width * 0.002),
          ),
          child: Text(
            scene.label,
            style: TextStyle(
              fontFamily: _font,
              color: scene.light ? const Color(0xFF8A6A22) : AppColors.gold,
              fontSize: width * 0.034,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(height: width * 0.03),
        Text(
          scene.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: _font,
            color: titleColor,
            fontSize: width * 0.088,
            fontWeight: FontWeight.w700,
            height: 1.25,
          ),
        ),
        SizedBox(height: width * 0.018),
        Text(
          scene.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: _font,
            color: subColor,
            fontSize: width * 0.042,
            fontWeight: FontWeight.w500,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

/// Width that sizes text and spacing: the canvas width on phones, and a phone-like
/// width on wider canvases (Duo) so headlines don't crowd out the device.
double _typeWidth(Size canvas) => canvas.width / canvas.height > 0.5 ? canvas.height * 0.46 : canvas.width;

Widget _canvasRoot(Widget child) {
  return Directionality(
    textDirection: _rtl ? TextDirection.rtl : TextDirection.ltr,
    child: DefaultTextStyle(
      style: const TextStyle(fontFamily: _font),
      child: child,
    ),
  );
}

Widget _marketing(_Scene scene, Widget app, Size canvas, {required double phoneRatio}) {
  final w = _typeWidth(canvas);
  final phoneW = canvas.width * phoneRatio;
  return _canvasRoot(
    MediaQuery(
      data: MediaQueryData(size: canvas),
      child: _Background(
        light: scene.light,
        child: Column(
          children: [
            SizedBox(height: w * 0.11),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.07),
              child: _Headline(scene: scene, width: w),
            ),
            SizedBox(height: w * 0.07),
            Expanded(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: _PhoneFrame(width: phoneW, darkApp: scene.darkApp, child: app),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

const _languagesScene = _Scene(file: '08_languages', light: true, build: _noApp);

Widget _noApp(_Env _) => const SizedBox();

/// Order on the slide, left to right; the middle phone is in front.
const _langNames = {'ar': 'العربية', 'en': 'English', 'ur': 'اردو'};

/// Left to right; the set's own language is in the middle, in front.
List<(String, String)> get _slideLanguages => [
  for (final code in switch (_lang) {
    'en' => ['ar', 'en', 'ur'],
    'ur' => ['en', 'ur', 'ar'],
    _ => ['en', 'ar', 'ur'],
  })
    (code, _langNames[code]!),
];

Widget _languagesSlide(Map<String, ui.Image> shots, Size canvas, {required double phoneRatio}) {
  final w = _typeWidth(canvas);
  final centerW = canvas.width * phoneRatio * 0.78;
  final sideW = centerW * 0.84;
  final pillH = w * 0.085;

  Widget pill(String text, {required bool front}) => Container(
    height: pillH,
    padding: EdgeInsets.symmetric(horizontal: w * 0.045, vertical: pillH * 0.18),
    decoration: BoxDecoration(
      color: front ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(100),
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.6), width: w * 0.002),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontFamily: _font,
        color: front ? Colors.white : AppColors.primary,
        fontSize: w * 0.04,
        fontWeight: FontWeight.w700,
        height: 1.1,
      ),
    ),
  );

  Widget phone(int i, {required double centerX, required double top, required double width, double angle = 0}) {
    final (code, _) = _slideLanguages[i];
    final frameW = width * 1.064;
    return Positioned(
      left: centerX - frameW / 2,
      top: top,
      width: frameW,
      child: Transform.rotate(
        angle: angle,
        alignment: Alignment.topCenter,
        child: _PhoneFrame(
          width: width,
          darkApp: false,
          child: RawImage(image: shots[code], fit: BoxFit.fill),
        ),
      ),
    );
  }

  return _canvasRoot(
    MediaQuery(
      data: MediaQueryData(size: canvas),
      child: _Background(
        light: true,
        child: Column(
          children: [
            SizedBox(height: w * 0.11),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: w * 0.07),
              child: _Headline(scene: _languagesScene, width: w),
            ),
            SizedBox(height: w * 0.05),
            // Labels in the same left-to-right order as the phones below.
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final (i, (_, name)) in _slideLanguages.indexed) ...[
                    if (i > 0) SizedBox(width: w * 0.03),
                    pill(name, front: i == 1),
                  ],
                ],
              ),
            ),
            SizedBox(height: w * 0.06),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final mid = box.maxWidth / 2;
                  final spread = centerW * 0.7;
                  final drop = centerW * 0.16;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      phone(0, centerX: mid - spread, top: drop, width: sideW, angle: -0.05),
                      phone(2, centerX: mid + spread, top: drop, width: sideW, angle: 0.05),
                      phone(1, centerX: mid, top: 0, width: centerW),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Renders an app screen (the Today screen by default) in [lang] at phone resolution.
Future<ui.Image> _captureApp(
  WidgetTester tester,
  String lang, {
  Widget Function(_Env env)? home,
  bool dark = false,
  bool beforeRamadan = false,
}) async {
  // The screen is laid out at phone size, whatever the size of the picture it goes in.
  final (oldSize, oldRatio) = (tester.view.physicalSize, tester.view.devicePixelRatio);
  tester.view.physicalSize = _phone * 3;
  tester.view.devicePixelRatio = 3;
  final env = (await tester.runAsync(() => _makeEnv(lang: lang, beforeRamadan: beforeRamadan)))!;
  final key = GlobalKey();
  await tester.pumpWidget(
    Align(
      alignment: Alignment.topLeft,
      child: RepaintBoundary(
        key: key,
        child: SizedBox.fromSize(
          size: _phone,
          child: _app(env, dark: dark, home: home?.call(env) ?? const HomeShell()),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 500));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump(const Duration(milliseconds: 500));
  final image = (await tester.runAsync(
    () => (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 3),
  ))!;
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
  tester.view.physicalSize = oldSize;
  tester.view.devicePixelRatio = oldRatio;
  return image;
}

Widget _closingSlide(Size canvas) {
  final w = _typeWidth(canvas);
  Widget pill(IconData icon, String text) => Container(
    margin: EdgeInsets.only(bottom: w * 0.035),
    padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: w * 0.032),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(w * 0.05),
      border: Border.all(color: AppColors.gold.withValues(alpha: 0.35), width: w * 0.002),
    ),
    child: Row(
      children: [
        Icon(icon, color: AppColors.gold, size: w * 0.065),
        SizedBox(width: w * 0.035),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontFamily: _font, color: Colors.white, fontSize: w * 0.046, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );

  return _canvasRoot(
    MediaQuery(
      data: MediaQueryData(size: canvas),
      child: _Background(
        light: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.09),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: w * 0.36,
                height: w * 0.36,
                child: const CustomPaint(painter: _LogoPainter()),
              ),
              SizedBox(height: w * 0.07),
              Text(
                _tr(const {'ar': 'صدقة جارية', 'en': 'Sadaqah jariyah', 'ur': 'صدقۂ جاریہ'}),
                style: TextStyle(
                  fontFamily: _font,
                  color: Colors.white,
                  fontSize: w * 0.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: w * 0.02),
              Text(
                _tr(const {
                  'ar': 'رفيق رمضان مجاني لوجه الله',
                  'en': 'Rafiq Ramadan is free, for the sake of Allah',
                  'ur': 'رفیقِ رمضان اللہ کی رضا کے لیے مفت ہے',
                }),
                style: TextStyle(
                  fontFamily: _font,
                  color: AppColors.gold,
                  fontSize: w * 0.048,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: w * 0.09),
              pill(
                Icons.money_off_rounded,
                _tr(const {
                  'ar': 'مجاني بالكامل، بلا اشتراكات',
                  'en': 'Completely free, no subscriptions',
                  'ur': 'مکمل مفت، کوئی سبسکرپشن نہیں',
                }),
              ),
              pill(
                Icons.block_rounded,
                _tr(const {'ar': 'بلا إعلانات إطلاقاً', 'en': 'No ads, ever', 'ur': 'کوئی اشتہار نہیں'}),
              ),
              pill(
                Icons.lock_outline_rounded,
                _tr(const {
                  'ar': 'لا يجمع أي بيانات عنك',
                  'en': 'Collects no data about you',
                  'ur': 'آپ کا کوئی ڈیٹا جمع نہیں کرتا',
                }),
              ),
              pill(
                Icons.wifi_off_rounded,
                _tr(const {
                  'ar': 'المصحف يعمل بدون إنترنت',
                  'en': 'The Quran works offline',
                  'ur': 'قرآن انٹرنیٹ کے بغیر چلتا ہے',
                }),
              ),
              SizedBox(height: w * 0.06),
              Text(
                _tr(const {
                  'ar': 'لا تنسونا من صالح دعائكم',
                  'en': 'Please remember us in your duas',
                  'ur': 'ہمیں اپنی دعاؤں میں یاد رکھیں',
                }),
                style: TextStyle(fontFamily: _font, color: Colors.white.withValues(alpha: 0.75), fontSize: w * 0.042),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

Widget _featureGraphic(Widget app, Size canvas) {
  final w = canvas.width;
  final h = canvas.height;
  return _canvasRoot(
    MediaQuery(
      data: MediaQueryData(size: canvas),
      child: _Background(
        light: false,
        child: Stack(
          children: [
            Positioned(
              right: w * 0.05,
              top: 0,
              bottom: 0,
              width: w * 0.52,
              child: Row(
                children: [
                  SizedBox(
                    width: h * 0.36,
                    height: h * 0.36,
                    child: const CustomPaint(painter: _LogoPainter()),
                  ),
                  SizedBox(width: w * 0.03),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _tr(const {'ar': 'رفيق رمضان', 'en': 'Rafiq Ramadan', 'ur': 'رفیقِ رمضان'}),
                          style: TextStyle(
                            fontFamily: _font,
                            color: Colors.white,
                            fontSize: h * 0.135,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: h * 0.02),
                        Text(
                          _tr(const {
                            'ar': 'قرآن • تلاوات • أذكار • ختمة',
                            'en': 'Quran • Recitations\nAdhkar • Khatma',
                            'ur': 'قرآن • تلاوت • اذکار • ختم',
                          }),
                          style: TextStyle(
                            fontFamily: _font,
                            color: AppColors.gold,
                            fontSize: h * 0.056,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: h * 0.035),
                        Text(
                          _tr(const {
                            'ar': 'صدقة جارية، مجاني وبلا إعلانات',
                            'en': 'Sadaqah jariyah,\nfree with no ads',
                            'ur': 'صدقۂ جاریہ، مفت اور بلا اشتہار',
                          }),
                          style: TextStyle(
                            fontFamily: _font,
                            color: Colors.white.withValues(alpha: 0.78),
                            fontSize: h * 0.048,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: w * 0.05,
              top: h * 0.16,
              child: Transform.rotate(
                angle: -0.12,
                child: _PhoneFrame(width: h * 0.62, darkApp: false, child: app),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// A 24-bit PNG: Google Play refuses images with an alpha channel.
Uint8List _opaquePng(ByteData rgba, int width, int height) {
  final rows = Uint8List((width * 3 + 1) * height);
  var to = 0;
  for (var y = 0, from = 0; y < height; y++) {
    to++; // Row filter 0: none.
    for (var x = 0; x < width; x++, from += 4) {
      if (rgba.getUint8(from + 3) != 255) throw StateError('See-through pixel at $x, $y');
      for (var c = 0; c < 3; c++) {
        rows[to++] = rgba.getUint8(from + c);
      }
    }
  }

  final out = BytesBuilder()..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  Uint8List number(int value) => (ByteData(4)..setUint32(0, value)).buffer.asUint8List();
  void chunk(String type, List<int> data) {
    final body = [...type.codeUnits, ...data];
    var crc = 0xFFFFFFFF;
    for (final byte in body) {
      crc ^= byte;
      for (var k = 0; k < 8; k++) {
        crc = crc.isOdd ? 0xEDB88320 ^ (crc >> 1) : crc >> 1;
      }
    }
    out
      ..add(number(data.length))
      ..add(body)
      ..add(number(crc ^ 0xFFFFFFFF));
  }

  // 8 bits per channel, colour type 2 (RGB).
  chunk('IHDR', [...number(width), ...number(height), 8, 2, 0, 0, 0]);
  chunk('IDAT', ZLibCodec(level: 9).encode(rows));
  chunk('IEND', const []);
  return out.toBytes();
}

Future<void> _render(
  WidgetTester tester, {
  required Size pixels,
  required double ratio,
  required String path,
  required Widget Function(_Env env) build,
  Future<void> Function(WidgetTester tester)? interact,
  bool beforeRamadan = false,
}) async {
  tester.view.physicalSize = pixels;
  tester.view.devicePixelRatio = ratio;
  final env = (await tester.runAsync(() => _makeEnv(beforeRamadan: beforeRamadan)))!;
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: build(env)));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump(const Duration(milliseconds: 500));
  if (interact != null) await interact(tester);

  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: ratio);
    final bytes = _android
        ? _opaquePng((await image.toByteData())!, image.width, image.height)
        : (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
    final file = File('${_outDir.path}/$path');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  });
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

// ---------------------------------------------------------------------------
// App Store creative assets (iOS 27 product page header and search results).
// Apple asks for one clear idea, key elements in the centre so no orientation
// clips them, and localized text for every language the app supports.

typedef _CreativeText = ({String name, String tagline, String headline, String sub});

const _creativeText = <String, _CreativeText>{
  'ar': (
    name: 'رفيق رمضان',
    tagline: 'رفيقك إلى القرآن والذكر في الشهر الكريم',
    headline: 'قرآن وأذكار وأذان في وقته',
    sub: 'ختمة بخطة ذكية، تلاوات بدون إنترنت، وتذكير بالسحور والإفطار',
  ),
  'en': (
    name: 'Rafiq Ramadan',
    tagline: 'Your companion for the Quran and dhikr this Ramadan',
    headline: 'Quran, adhkar and the adhan on time',
    sub: 'A smart khatma plan, offline recitations and iftar reminders',
  ),
  'ur': (
    name: 'رفیقِ رمضان',
    tagline: 'رمضان میں قرآن اور ذکر کا آپ کا ساتھی',
    headline: 'قرآن، اذکار اور بروقت اذان',
    sub: 'ختم کا سمارٹ منصوبہ، انٹرنیٹ کے بغیر تلاوت، اور سحری و افطار کی یاد دہانی',
  ),
};

Widget _creativeRoot(String lang, Size canvas, Widget child) {
  return Directionality(
    textDirection: lang == 'en' ? TextDirection.ltr : TextDirection.rtl,
    child: DefaultTextStyle(
      style: const TextStyle(fontFamily: _font),
      child: MediaQuery(
        data: MediaQueryData(size: canvas),
        child: _Background(light: false, child: child),
      ),
    ),
  );
}

/// Product page header: the brand alone, centred, sized from the height so the
/// 16:9 and 21:9 versions keep the same block in the middle.
Widget _headerAsset(String lang, Size canvas) {
  final t = _creativeText[lang]!;
  final h = canvas.height;
  return _creativeRoot(
    lang,
    canvas,
    Stack(
      fit: StackFit.expand,
      children: [
        Center(
          child: Container(
            width: h * 1.1,
            height: h * 1.1,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppColors.gold.withValues(alpha: 0.22), AppColors.gold.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        Center(
          child: SizedBox(
            width: h * 1.15,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: h * 0.26,
                  height: h * 0.26,
                  child: const CustomPaint(painter: _LogoPainter()),
                ),
                SizedBox(height: h * 0.05),
                Text(
                  t.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _font,
                    color: Colors.white,
                    fontSize: h * 0.135,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: h * 0.025),
                Text(
                  t.tagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _font,
                    color: AppColors.gold,
                    fontSize: h * 0.052,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Search result: the purpose in one line, then the real app on three phones.
Widget _searchAsset(String lang, List<ui.Image> shots, List<bool> darkApps, Size canvas) {
  final t = _creativeText[lang]!;
  final h = canvas.height;
  final centerW = h * 0.36;
  final sideW = centerW * 0.88;
  Widget phone(int i, double width) => _PhoneFrame(
    width: width,
    darkApp: darkApps[i],
    child: RawImage(image: shots[i], fit: BoxFit.fill),
  );
  return _creativeRoot(
    lang,
    canvas,
    Column(
      children: [
        SizedBox(height: h * 0.07),
        // Text stays in the middle ~70% so narrower crops never cut it.
        SizedBox(
          width: h * 1.05,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              t.headline,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _font,
                color: Colors.white,
                fontSize: h * 0.075,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        SizedBox(height: h * 0.015),
        SizedBox(
          width: h * 1.05,
          child: Text(
            t.sub,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: _font,
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: h * 0.034,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
        ),
        SizedBox(height: h * 0.05),
        Expanded(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: OverflowBox(
              alignment: Alignment.topCenter,
              maxHeight: double.infinity,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: h * 0.06),
                    child: phone(0, sideW),
                  ),
                  SizedBox(width: h * 0.05),
                  phone(1, centerW),
                  SizedBox(width: h * 0.05),
                  Padding(
                    padding: EdgeInsets.only(top: h * 0.06),
                    child: phone(2, sideW),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Social media: Facebook post (1080 × 1350) and WhatsApp status (1080 × 1920),
// in three stages: teaser, coming soon, launch. Plus the video's frame and end card.

enum _Social { teaser, soon, launch, videoFrame, videoEnd }

Widget _pillText(String text, double w, {bool filled = false}) => Container(
  padding: EdgeInsets.symmetric(horizontal: w * 0.05, vertical: w * 0.016),
  decoration: BoxDecoration(
    color: filled ? AppColors.gold : AppColors.gold.withValues(alpha: 0.16),
    borderRadius: BorderRadius.circular(100),
    border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: w * 0.003),
  ),
  child: Text(
    text,
    style: TextStyle(
      fontFamily: _font,
      color: filled ? AppColors.primary : AppColors.gold,
      fontSize: w * 0.045,
      fontWeight: FontWeight.w700,
    ),
  ),
);

Widget _socialAsset(_Social kind, Size canvas, {ui.Image? phone, String? caption}) {
  final w = canvas.width;
  final tall = canvas.height / canvas.width > 1.6;
  Text text(String t, double size, Color color, {FontWeight weight = FontWeight.w700, double height = 1.3}) => Text(
    t,
    textAlign: TextAlign.center,
    style: TextStyle(fontFamily: _font, color: color, fontSize: w * size, fontWeight: weight, height: height),
  );
  Widget logo(double size) => SizedBox(
    width: w * size,
    height: w * size,
    child: const CustomPaint(painter: _LogoPainter()),
  );
  // The glow spills outside the logo without taking layout space.
  Widget glow(double logoSize) => SizedBox.square(
    dimension: w * logoSize,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -w * logoSize / 2,
          top: -w * logoSize / 2,
          width: w * logoSize * 2,
          height: w * logoSize * 2,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [AppColors.gold.withValues(alpha: 0.25), AppColors.gold.withValues(alpha: 0)],
              ),
            ),
          ),
        ),
        logo(logoSize),
      ],
    ),
  );
  Widget phoneShot(double width) => _PhoneFrame(
    width: width,
    darkApp: false,
    child: RawImage(image: phone, fit: BoxFit.fill),
  );
  final features = Wrap(
    alignment: WrapAlignment.center,
    spacing: w * 0.02,
    runSpacing: w * 0.02,
    children: [
      for (final f in ['المصحف كاملاً', 'تلاوات', 'خطة ختمة', 'الأذان', 'الأذكار', 'السبحة'])
        Container(
          padding: EdgeInsets.symmetric(horizontal: w * 0.032, vertical: w * 0.012),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: w * 0.002),
          ),
          child: text(f, 0.036, Colors.white, weight: FontWeight.w600, height: 1.2),
        ),
    ],
  );
  final free = text(
    'مجاني بالكامل • بلا إعلانات • صدقة جارية',
    0.04,
    Colors.white.withValues(alpha: 0.8),
    weight: FontWeight.w500,
  );

  final Widget body = switch (kind) {
    _Social.teaser => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        glow(tall ? 0.42 : 0.26),
        SizedBox(height: w * 0.08),
        text('رمضان هذا العام', 0.1, Colors.white),
        text('سيكون مختلفاً', 0.1, AppColors.gold),
        SizedBox(height: w * 0.05),
        text('رفيقٌ جديد للقرآن والذكر', 0.05, Colors.white.withValues(alpha: 0.75), weight: FontWeight.w500),
        SizedBox(height: w * 0.1),
        _pillText('قريباً', w),
      ],
    ),
    _Social.soon || _Social.launch => Column(
      children: [
        SizedBox(height: w * (tall ? 0.16 : 0.07)),
        _pillText(kind == _Social.soon ? 'قريباً على آيفون وأندرويد' : 'متاح الآن', w, filled: true),
        SizedBox(height: w * 0.035),
        text('رفيق رمضان', tall ? 0.13 : 0.11, Colors.white, height: 1.15),
        SizedBox(height: w * 0.015),
        text('رفيقك إلى القرآن والذكر في الشهر الكريم', 0.045, AppColors.gold, weight: FontWeight.w600),
        if (tall) ...[
          SizedBox(height: w * 0.05),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.06),
            child: features,
          ),
        ],
        SizedBox(height: w * 0.06),
        Expanded(
          // The phone fades out at the bottom so the footer below never sits on it.
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.86, 1],
              colors: [Colors.white, Colors.transparent],
            ).createShader(r),
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topCenter,
                maxHeight: double.infinity,
                child: phoneShot(w * (tall ? 0.58 : 0.46)),
              ),
            ),
          ),
        ),
        SizedBox(height: w * 0.02),
        text(
          kind == _Social.soon ? 'انتظرونا قبل رمضان بإذن الله' : 'حمّله مجاناً من App Store و Google Play',
          0.045,
          Colors.white,
        ),
        SizedBox(height: w * 0.012),
        free,
        SizedBox(height: w * (tall ? 0.1 : 0.05)),
      ],
    ),
    _Social.videoFrame => Column(
      children: [
        SizedBox(height: w * (tall ? 0.12 : 0.05)),
        text('رفيق رمضان', 0.1, Colors.white, height: 1.15),
        SizedBox(height: w * 0.02),
        _pillText('متاح الآن على آيفون وأندرويد', w),
        if (caption != null) ...[SizedBox(height: w * 0.035), text(caption, 0.06, AppColors.gold, height: 1.2)],
      ],
    ),
    _Social.videoEnd => Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        glow(tall ? 0.4 : 0.2),
        SizedBox(height: w * 0.07),
        text('رفيق رمضان', 0.13, Colors.white, height: 1.15),
        SizedBox(height: w * 0.02),
        text('رفيقك إلى القرآن والذكر في الشهر الكريم', 0.048, AppColors.gold, weight: FontWeight.w600),
        SizedBox(height: w * 0.07),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: w * 0.06),
          child: features,
        ),
        SizedBox(height: w * 0.08),
        _pillText('متاح الآن', w, filled: true),
        SizedBox(height: w * 0.045),
        text('حمّله مجاناً من App Store و Google Play', 0.047, Colors.white),
        SizedBox(height: w * 0.015),
        free,
      ],
    ),
  };

  return _creativeRoot('ar', canvas, body);
}

// ---------------------------------------------------------------------------
// Short videos, one for each feature: tool/promo_video/episodes/*.json holds the
// words and the timing, tool/promo_video/feature.swift puts the video together.

Widget _duaPicture(double width, DuaPictureStyle style, Dhikr dua) => Container(
  width: width,
  height: width * 16 / 9,
  clipBehavior: Clip.antiAlias,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(width * 0.06),
    boxShadow: [BoxShadow(color: Colors.black54, blurRadius: width * 0.12, offset: Offset(0, width * 0.04))],
  ),
  child: FittedBox(
    child: DuaPicture(text: dua.text, source: dua.source, shape: DuaPictureShape.status, style: style),
  ),
);

/// A place of the recording, given in the simulator's 721 x 1568 points.
Widget _shotCard(ui.Image shot, List<num> rect, double width) {
  final k = width / rect[2];
  final shadow = BoxShadow(color: Colors.black45, blurRadius: width * 0.08, offset: Offset(0, width * 0.03));
  return Container(
    width: width,
    height: rect[3] * k,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(46 * k), boxShadow: [shadow]),
    child: Stack(
      textDirection: TextDirection.ltr,
      children: [
        Positioned(
          left: -rect[0] * k,
          top: -rect[1] * k,
          width: 721 * k,
          height: 1568 * k,
          child: RawImage(image: shot, fit: BoxFit.fill, filterQuality: FilterQuality.high),
        ),
      ],
    ),
  );
}

Widget _shotPhone(ui.Image shot, double width) => Container(
  padding: EdgeInsets.all(width * 0.024),
  decoration: BoxDecoration(
    color: const Color(0xFF121212),
    borderRadius: BorderRadius.circular(width * 0.163),
    boxShadow: [BoxShadow(color: Colors.black45, blurRadius: width * 0.12, offset: Offset(0, width * 0.04))],
  ),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(width * 0.139),
    child: RawImage(image: shot, width: width, height: width * 1568 / 721, fit: BoxFit.fill),
  ),
);

/// [part] is hook, result, end, or the number of a step.
Widget _episodeAsset(Map<String, dynamic> episode, String part, Size canvas, Map<String, ui.Image> shots) {
  final w = canvas.width;
  final tall = canvas.height / canvas.width > 1.6;
  Text text(String t, double size, Color color, {FontWeight weight = FontWeight.w700, double height = 1.3}) => Text(
    t,
    textAlign: TextAlign.center,
    style: TextStyle(fontFamily: _font, color: color, fontSize: w * size, fontWeight: weight, height: height),
  );
  final top = SizedBox(height: w * (tall ? 0.13 : 0.05));
  final series = _pillText('تعرّف على رفيقك  •  ${episode['number']}', w * 0.8);
  final duas = forgivenessDuas;

  final Widget body;
  switch (part) {
    case 'hook':
      final lines = (episode['hook'] as List).cast<String>();
      final width = w * (tall ? 0.5 : 0.33);
      Widget tilted(double x, double angle, double scale, DuaPictureStyle style, int i) => Align(
        alignment: Alignment(x, 0.1),
        child: Transform.rotate(angle: angle, child: _duaPicture(width * scale, style, duas[i])),
      );
      body = Column(
        children: [
          top,
          series,
          SizedBox(height: w * 0.045),
          text(lines[0], tall ? 0.13 : 0.1, Colors.white, height: 1.2),
          text(lines[1], tall ? 0.13 : 0.1, AppColors.gold, height: 1.2),
          SizedBox(height: w * 0.02),
          text(episode['hookSub'] as String, 0.048, Colors.white70, weight: FontWeight.w500),
          if (shots['hook'] case final shot?)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: w * (tall ? 0.08 : 0.05)),
                child: FittedBox(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: w * 0.08),
                    child: Column(
                      children: [
                        for (final (i, rect) in ((episode['hookShot'] as Map)['rects'] as List).indexed) ...[
                          if (i > 0) SizedBox(height: w * 0.05),
                          _shotCard(shot, (rect as List).cast<num>(), w * 0.84),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: Stack(
                children: [
                  tilted(-0.85, -0.12, 0.86, DuaPictureStyle.night, 1),
                  tilted(0.85, 0.12, 0.86, DuaPictureStyle.light, 2),
                  tilted(0, 0, 1, DuaPictureStyle.green, 0),
                ],
              ),
            ),
        ],
      );
    case 'result':
      body = Column(
        children: [
          top,
          series,
          SizedBox(height: w * 0.045),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.05),
            child: text(episode['result'] as String, 0.07, Colors.white),
          ),
          Expanded(
            child: Center(
              child: switch (shots['result']) {
                final shot? => _shotPhone(shot, w * (tall ? 0.56 : 0.375)),
                null => _duaPicture(w * (tall ? 0.72 : 0.44), DuaPictureStyle.light, duas[0]),
              },
            ),
          ),
        ],
      );
    case 'end':
      body = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox.square(
            dimension: w * (tall ? 0.36 : 0.26),
            child: const CustomPaint(painter: _LogoPainter()),
          ),
          SizedBox(height: w * 0.05),
          text('رفيق رمضان', 0.13, Colors.white, height: 1.15),
          SizedBox(height: w * 0.02),
          text('رفيقك إلى القرآن والذكر في الشهر الكريم', 0.048, AppColors.gold, weight: FontWeight.w600),
          SizedBox(height: w * 0.09),
          _pillText('حمّله مجاناً', w * 1.15, filled: true),
          SizedBox(height: w * 0.035),
          text('App Store  •  Google Play', 0.047, Colors.white),
          SizedBox(height: w * 0.015),
          text('بلا إعلانات • صدقة جارية', 0.04, Colors.white70, weight: FontWeight.w500),
        ],
      );
    default:
      final step = (episode['steps'] as List)[int.parse(part) - 1] as Map<String, dynamic>;
      body = Column(
        children: [
          top,
          series,
          SizedBox(height: w * 0.035),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: w * 0.04),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: w * 0.095,
                  height: w * 0.095,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                  child: text(arNum(part), 0.055, AppColors.primary, height: 1.1),
                ),
                SizedBox(width: w * 0.025),
                Flexible(child: text(step['text'] as String, 0.054, Colors.white, height: 1.25)),
              ],
            ),
          ),
        ],
      );
  }
  return _creativeRoot(
    'ar',
    canvas,
    Localizations(locale: const Locale('ar'), delegates: AppLocalizations.localizationsDelegates, child: body),
  );
}

void main() {
  setUpAll(() async {
    await _loadFont(_font, [
      'assets/fonts/IBMPlexSansArabic-Regular.ttf',
      'assets/fonts/IBMPlexSansArabic-Medium.ttf',
      'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
      'assets/fonts/IBMPlexSansArabic-Bold.ttf',
    ]);
    await _loadFont('AmiriQuran', ['assets/fonts/AmiriQuran-Regular.ttf']);
    await _loadFont('MaterialIcons', ['$_flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  });

  const targets = {
    'ios_6.9': (pixels: Size(1320, 2868), phone: 0.78),
    'ios_6.3': (pixels: Size(1206, 2622), phone: 0.78),
    'ios_duo': (pixels: Size(2007, 2853), phone: 0.52),
    'ipad_13': (pixels: Size(2064, 2752), phone: 0.5),
    'android_phone': (pixels: Size(1080, 1920), phone: 0.64),
  };

  for (final lang in ['ar', 'en', 'ur']) {
    for (final entry in targets.entries) {
      final canvas = entry.value.pixels / 3;
      final android = entry.key == 'android_phone';
      for (final scene in _scenes) {
        if (android && scene.iosOnly) continue;
        testWidgets('$lang ${entry.key} ${scene.file}', (tester) async {
          addTearDown(tester.view.reset);
          _lang = lang;
          _android = android;
          addTearDown(() => _android = false);
          await _render(
            tester,
            pixels: entry.value.pixels,
            ratio: 3,
            path: '$_langDir${entry.key}/${scene.file}.png',
            build: (env) => _marketing(
              scene,
              _app(env, dark: scene.darkApp, home: scene.build(env)),
              canvas,
              phoneRatio: entry.value.phone,
            ),
            interact: scene.interact,
            beforeRamadan: scene.beforeRamadan,
          );
        });
      }
      testWidgets('$lang ${entry.key} 08_languages', (tester) async {
        addTearDown(tester.view.reset);
        _lang = lang;
        _android = android;
        addTearDown(() => _android = false);
        tester.view.physicalSize = entry.value.pixels;
        tester.view.devicePixelRatio = 3;
        final shots = {for (final (code, _) in _slideLanguages) code: await _captureApp(tester, code)};
        await _render(
          tester,
          pixels: entry.value.pixels,
          ratio: 3,
          path: '$_langDir${entry.key}/08_languages.png',
          build: (_) => _languagesSlide(shots, canvas, phoneRatio: entry.value.phone),
        );
        for (final image in shots.values) {
          image.dispose();
        }
      });
      if (android) continue;
      testWidgets('$lang ${entry.key} 10_sadaqah', (tester) async {
        addTearDown(tester.view.reset);
        _lang = lang;
        await _render(
          tester,
          pixels: entry.value.pixels,
          ratio: 3,
          path: '$_langDir${entry.key}/10_sadaqah.png',
          build: (_) => _closingSlide(canvas),
        );
      });
    }
  }

  const social = {
    'post_1080x1350': (pixels: Size(1080, 1350), ratio: 3.0),
    'status_1080x1920': (pixels: Size(1080, 1920), ratio: 3.0),
  };
  for (final kind in [_Social.teaser, _Social.soon, _Social.launch]) {
    for (final e in social.entries) {
      testWidgets('social ${kind.name} ${e.key}', (tester) async {
        addTearDown(tester.view.reset);
        _lang = 'ar';
        tester.view.physicalSize = e.value.pixels;
        tester.view.devicePixelRatio = e.value.ratio;
        final phone = kind == _Social.teaser ? null : await _captureApp(tester, 'ar', beforeRamadan: true);
        await _render(
          tester,
          pixels: e.value.pixels,
          ratio: e.value.ratio,
          path: 'social/${kind.index + 1}_${kind.name}_${e.key}.png',
          build: (_) => _socialAsset(kind, e.value.pixels / e.value.ratio, phone: phone),
        );
        phone?.dispose();
      });
    }
  }
  const captions = ['المواقيت وعدّاد رمضان', 'المصحف مع التلاوة', 'ختمتك وختمة العائلة', 'شارك الدعاء كصورة'];
  // 9:16 for statuses and reels, 4:5 for the Facebook feed.
  for (final (suffix, size) in [('', const Size(1080, 1920)), ('_4x5', const Size(1080, 1350))]) {
    Future<void> render(WidgetTester tester, String name, _Social kind, {String? caption}) async {
      addTearDown(tester.view.reset);
      _lang = 'ar';
      await _render(
        tester,
        pixels: size,
        ratio: 3,
        path: 'social/video/parts/$name$suffix.png',
        build: (_) => _socialAsset(kind, size / 3, caption: caption),
      );
    }

    for (var i = 0; i < captions.length; i++) {
      testWidgets('social video frame ${i + 1}$suffix', (tester) async {
        await render(tester, 'frame_${i + 1}', _Social.videoFrame, caption: captions[i]);
      });
    }
    testWidgets('social video end$suffix', (tester) => render(tester, 'end', _Social.videoEnd));
  }

  for (final file in Directory('tool/promo_video/episodes').listSync().whereType<File>()) {
    final name = file.uri.pathSegments.last;
    if (!name.endsWith('.json')) continue;
    final episode = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final id = name.substring(0, name.length - 5);
    final parts = ['hook', for (var i = 1; i <= (episode['steps'] as List).length; i++) '$i', 'result', 'end'];
    for (final (suffix, size) in [('', const Size(1080, 1920)), ('_4x5', const Size(1080, 1350))]) {
      testWidgets('episode $id$suffix', (tester) async {
        addTearDown(tester.view.reset);
        _lang = 'ar';
        // Tests draw shadows as solid blocks unless told otherwise.
        debugDisableShadows = false;
        final shots = <String, ui.Image>{};
        await tester.runAsync(() async {
          for (final name in ['hook', 'result']) {
            if (episode['${name}Shot'] == null) continue;
            final bytes = await File('${_outDir.path}/social/features/parts/${id}_${name}Shot.png').readAsBytes();
            shots[name] = (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;
          }
        });
        for (final part in parts) {
          await _render(
            tester,
            pixels: size,
            ratio: 3,
            path: 'social/features/parts/${id}_$part$suffix.png',
            build: (_) => _episodeAsset(episode, part, size / 3, shots),
          );
        }
        debugDisableShadows = true;
      });
    }
  }

  const creative = 'app_store_creative';
  const headers = {
    'header_5244x2950': (pixels: Size(5244, 2950), ratio: 4.0),
    'header_3840x1646': (pixels: Size(3840, 1646), ratio: 3.0),
  };
  const searches = {
    'search_3840x2560': (pixels: Size(3840, 2560), ratio: 3.0),
    'search_1920x1280': (pixels: Size(1920, 1280), ratio: 1.5),
  };
  for (final lang in _creativeText.keys) {
    for (final e in headers.entries) {
      testWidgets('creative $lang ${e.key}', (tester) async {
        addTearDown(tester.view.reset);
        _lang = lang;
        await _render(
          tester,
          pixels: e.value.pixels,
          ratio: e.value.ratio,
          path: '$creative/$lang/${e.key}.png',
          build: (_) => _headerAsset(lang, e.value.pixels / e.value.ratio),
        );
      });
    }
    for (final e in searches.entries) {
      testWidgets('creative $lang ${e.key}', (tester) async {
        addTearDown(tester.view.reset);
        _lang = lang;
        tester.view.physicalSize = e.value.pixels;
        tester.view.devicePixelRatio = e.value.ratio;
        // Left to right: adhkar, the Today screen in front, the mushaf with recitation.
        final darkApps = [false, false, true];
        final shots = [
          await _captureApp(tester, lang, home: (_) => DhikrListView(category: adhkarCategories.first)),
          await _captureApp(tester, lang),
          await _captureApp(tester, lang, dark: true, home: _mushafScene.build),
        ];
        await _render(
          tester,
          pixels: e.value.pixels,
          ratio: e.value.ratio,
          path: '$creative/$lang/${e.key}.png',
          build: (_) => _searchAsset(lang, shots, darkApps, e.value.pixels / e.value.ratio),
        );
        for (final image in shots) {
          image.dispose();
        }
      });
    }
  }

  for (final lang in ['ar', 'en', 'ur']) {
    testWidgets('$lang google play feature graphic', (tester) async {
      addTearDown(tester.view.reset);
      _lang = lang;
      _android = true;
      addTearDown(() => _android = false);
      await _render(
        tester,
        pixels: const Size(1024, 500),
        ratio: 2,
        path: '${_langDir}android_phone/feature_graphic.png',
        build: (env) => _featureGraphic(_app(env, dark: false, home: const HomeShell()), const Size(512, 250)),
      );
    });
  }
}
