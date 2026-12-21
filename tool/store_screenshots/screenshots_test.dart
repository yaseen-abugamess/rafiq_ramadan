// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/services/notification_service.dart';
import 'package:rafiq_ramadan/core/state/app_scope.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/khatma_controller.dart';
import 'package:rafiq_ramadan/core/state/prayer_controller.dart';
import 'package:rafiq_ramadan/core/state/recitation_controller.dart';
import 'package:rafiq_ramadan/core/state/reminder_settings.dart';
import 'package:rafiq_ramadan/core/state/settings_controller.dart';
import 'package:rafiq_ramadan/core/theme/app_colors.dart';
import 'package:rafiq_ramadan/core/theme/app_theme.dart';
import 'package:rafiq_ramadan/core/utils/arabic.dart';
import 'package:rafiq_ramadan/core/utils/hijri_date.dart';
import 'package:rafiq_ramadan/features/adhkar/data/adhkar_data.dart';
import 'package:rafiq_ramadan/features/adhkar/view/dhikr_list_view.dart';
import 'package:rafiq_ramadan/features/downloads/view/downloads_view.dart';
import 'package:rafiq_ramadan/features/mushaf/view/mushaf_reader_view.dart';
import 'package:rafiq_ramadan/features/reminders/view/reminders_view.dart';
import 'package:rafiq_ramadan/features/shell/home_shell.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _phone = Size(393, 852);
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
    required this.prayer,
    required this.recitation,
    required this.downloads,
    required this.reminders,
    required this.notifications,
  });

  final SettingsController settings;
  final KhatmaController khatma;
  final PrayerController prayer;
  final RecitationController recitation;
  final AudioDownloadManager downloads;
  final ReminderSettings reminders;
  final NotificationService notifications;

  Widget scope(Widget child) => AppScope(
        settings: settings,
        khatma: khatma,
        prayer: prayer,
        recitation: recitation,
        downloads: downloads,
        reminders: reminders,
        notifications: notifications,
        child: child,
      );
}

Future<_Env> _makeEnv() async {
  final today = dateOnly(DateTime.now());
  final ramadanStart = dateOnly(HijriDate.nextRamadanStart(0));
  final inRamadan = HijriDate(0).isRamadan;
  final offset = inRamadan ? 0 : ramadanStart.difference(today).inDays + 11;

  SharedPreferences.setMockInitialValues({
    'hijriOffset': offset,
    'fontSize': 24.0,
    'lastPage': 28,
    'bookmarks': ['28', '50', '106', '282'],
    'p.lat': 21.4225,
    'p.lng': 39.8262,
    'n.enabled': true,
    'n.suhoorMinutes': 45,
    'k.start': today.subtract(const Duration(days: 11)).toIso8601String(),
    'k.count': 1,
    'k.days': 30,
    'k.dedication': 'والدي رحمه الله',
    'k.progress': 232,
    'k.dayStartProgress': 220,
    'k.dayStartDate': today.toIso8601String(),
    'audio.reciter': 'Alafasy_128kbps',
    'dl.completed': [for (final s in [1, 2, 3, 18, 36, 55, 56, 67, 112, 113, 114]) 'Alafasy_128kbps:$s'],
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

  return _Env(
    settings: SettingsController(prefs),
    khatma: KhatmaController(prefs),
    prayer: PrayerController(prefs),
    recitation: RecitationController(prefs, downloads),
    downloads: downloads,
    reminders: ReminderSettings(prefs),
    notifications: NotificationService(onTap: (_) {}),
  );
}

Widget _app(_Env env, {required bool dark, required Widget home}) {
  return env.scope(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light(),
    darkTheme: AppTheme.dark(),
    themeMode: dark ? ThemeMode.dark : ThemeMode.light,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
  ));
}

class _Scene {
  const _Scene({
    required this.file,
    required this.label,
    required this.title,
    required this.subtitle,
    required this.light,
    this.darkApp = false,
    required this.build,
    this.interact,
  });

  final String file;
  final String label;
  final String title;
  final String subtitle;
  final bool light;
  final bool darkApp;
  final Widget Function(_Env env) build;
  final Future<void> Function(WidgetTester tester)? interact;
}

final _scenes = <_Scene>[
  _Scene(
    file: '01_today',
    label: 'اليوم',
    title: 'رمضانك في شاشة واحدة',
    subtitle: 'عدّ تنازلي للإفطار، ووِرد اليوم، ودعاء موثّق',
    light: false,
    build: (_) => const HomeShell(),
  ),
  _Scene(
    file: '02_mushaf',
    label: 'المصحف والتلاوة',
    title: 'تلاوة تتبعها عيناك',
    subtitle: '١٢ قارئاً مع تظليل الآية وتقليب الصفحة تلقائياً',
    light: true,
    darkApp: true,
    build: (env) {
      env.recitation.debugShow(const AyahRef(2, 183));
      return MushafReaderView(initialPage: QuranRepository.pageOf(2, 183));
    },
  ),
  _Scene(
    file: '03_khatma',
    label: 'ختمتي',
    title: 'ختمتك بخطة ذكية',
    subtitle: 'إن فاتك يوم، نعيد توزيع الورد تلقائياً',
    light: false,
    build: (_) => const HomeShell(initialIndex: 3),
  ),
  _Scene(
    file: '04_adhkar',
    label: 'الأذكار',
    title: 'أذكار بمصادرها',
    subtitle: 'من القرآن والسنة الصحيحة، مع عدّاد لكل ذكر',
    light: true,
    build: (_) => DhikrListView(category: adhkarCategories.first),
    interact: (tester) async {
      await tester.tap(find.textContaining('آية الكرسي').first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text('رواه أبو داود والترمذي').first, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
    },
  ),
  _Scene(
    file: '05_reminders',
    label: 'التذكيرات',
    title: 'لا يفوتك سحور ولا إفطار',
    subtitle: 'تذكيرات تُحسب على جهازك حسب موقعك',
    light: false,
    build: (_) => const RemindersView(),
  ),
  _Scene(
    file: '06_offline',
    label: 'بدون إنترنت',
    title: 'استمع في أي مكان',
    subtitle: 'حمّل السور بصوت قارئك المفضّل',
    light: true,
    build: (_) => const DownloadsView(),
  ),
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
    canvas.drawCircle(Offset(mc.dx + moonR * 0.38, mc.dy - moonR * 0.16), moonR * 0.84, Paint()..color = AppColors.primary);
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
        borderRadius: BorderRadius.circular(width * 0.155),
        border: Border.all(color: const Color(0xFF4A504D), width: width * 0.006),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: width * 0.12, offset: Offset(0, width * 0.05)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(width * 0.125),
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
                            '9:41',
                            style: TextStyle(
                              fontFamily: _font,
                              color: statusColor,
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Icon(Icons.signal_cellular_alt, size: 18, color: statusColor),
                          const SizedBox(width: 5),
                          Icon(Icons.wifi, size: 18, color: statusColor),
                          const SizedBox(width: 5),
                          RotatedBox(quarterTurns: 1, child: Icon(Icons.battery_full, size: 22, color: statusColor)),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 11,
                  left: (_phone.width - 124) / 2,
                  child: Container(
                    width: 124,
                    height: 36,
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

Widget _canvasRoot(Widget child) {
  return Directionality(
    textDirection: TextDirection.rtl,
    child: DefaultTextStyle(
      style: const TextStyle(fontFamily: _font),
      child: child,
    ),
  );
}

Widget _marketing(_Scene scene, Widget app, Size canvas, {required double phoneRatio}) {
  final w = canvas.width;
  final phoneW = w * phoneRatio;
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

Widget _closingSlide(Size canvas) {
  final w = canvas.width;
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
              SizedBox(width: w * 0.36, height: w * 0.36, child: const CustomPaint(painter: _LogoPainter())),
              SizedBox(height: w * 0.07),
              Text(
                'صدقة جارية',
                style: TextStyle(fontFamily: _font, color: Colors.white, fontSize: w * 0.1, fontWeight: FontWeight.w700),
              ),
              SizedBox(height: w * 0.02),
              Text(
                'رفيق رمضان مجاني لوجه الله',
                style: TextStyle(fontFamily: _font, color: AppColors.gold, fontSize: w * 0.048, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: w * 0.09),
              pill(Icons.money_off_rounded, 'مجاني بالكامل، بلا اشتراكات'),
              pill(Icons.block_rounded, 'بلا إعلانات إطلاقاً'),
              pill(Icons.lock_outline_rounded, 'لا يجمع أي بيانات عنك'),
              pill(Icons.wifi_off_rounded, 'المصحف يعمل بدون إنترنت'),
              SizedBox(height: w * 0.06),
              Text(
                'لا تنسونا من صالح دعائكم',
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
                  SizedBox(width: h * 0.36, height: h * 0.36, child: const CustomPaint(painter: _LogoPainter())),
                  SizedBox(width: w * 0.03),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'رفيق رمضان',
                          style: TextStyle(fontFamily: _font, color: Colors.white, fontSize: h * 0.135, fontWeight: FontWeight.w700, height: 1.2),
                        ),
                        SizedBox(height: h * 0.02),
                        Text(
                          'قرآن • تلاوات • أذكار • ختمة',
                          style: TextStyle(fontFamily: _font, color: AppColors.gold, fontSize: h * 0.056, fontWeight: FontWeight.w600),
                        ),
                        SizedBox(height: h * 0.035),
                        Text(
                          'صدقة جارية، مجاني وبلا إعلانات',
                          style: TextStyle(fontFamily: _font, color: Colors.white.withValues(alpha: 0.78), fontSize: h * 0.048),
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

Future<void> _render(
  WidgetTester tester, {
  required Size pixels,
  required double ratio,
  required String path,
  required Widget Function(_Env env) build,
  Future<void> Function(WidgetTester tester)? interact,
}) async {
  tester.view.physicalSize = pixels;
  tester.view.devicePixelRatio = ratio;
  final env = (await tester.runAsync(_makeEnv))!;
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: build(env)));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
  await tester.pump(const Duration(milliseconds: 500));
  if (interact != null) await interact(tester);

  await tester.runAsync(() async {
    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: ratio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File('${_outDir.path}/$path');
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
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
    'android_phone': (pixels: Size(1080, 1920), phone: 0.64),
  };

  for (final entry in targets.entries) {
    final canvas = entry.value.pixels / 3;
    for (final scene in _scenes) {
      testWidgets('${entry.key} ${scene.file}', (tester) async {
        addTearDown(tester.view.reset);
        await _render(
          tester,
          pixels: entry.value.pixels,
          ratio: 3,
          path: '${entry.key}/${scene.file}.png',
          build: (env) => _marketing(
            scene,
            _app(env, dark: scene.darkApp, home: scene.build(env)),
            canvas,
            phoneRatio: entry.value.phone,
          ),
          interact: scene.interact,
        );
      });
    }
    testWidgets('${entry.key} 07_sadaqah', (tester) async {
      addTearDown(tester.view.reset);
      await _render(
        tester,
        pixels: entry.value.pixels,
        ratio: 3,
        path: '${entry.key}/07_sadaqah.png',
        build: (_) => _closingSlide(canvas),
      );
    });
  }

  testWidgets('google play feature graphic', (tester) async {
    addTearDown(tester.view.reset);
    await _render(
      tester,
      pixels: const Size(1024, 500),
      ratio: 2,
      path: 'android_phone/feature_graphic.png',
      build: (env) => _featureGraphic(_app(env, dark: false, home: const HomeShell()), const Size(512, 250)),
    );
  });
}
