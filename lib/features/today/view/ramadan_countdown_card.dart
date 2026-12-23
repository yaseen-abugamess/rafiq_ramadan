import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

/// The days left until Ramadan under a night sky. The moon shows tonight's
/// real phase, so it wanes to nothing as the new crescent comes near.
class RamadanCountdownCard extends StatefulWidget {
  const RamadanCountdownCard({
    super.key,
    required this.days,
    required this.start,
    required this.year,
    required this.hijriDay,
  });

  /// 0 once the first night has begun.
  final int days;
  final DateTime start;
  final int year;
  final int hijriDay;

  @override
  State<RamadanCountdownCard> createState() => _RamadanCountdownCardState();
}

class _RamadanCountdownCardState extends State<RamadanCountdownCard> with SingleTickerProviderStateMixin {
  late final _twinkle = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still) {
      _twinkle.stop();
    } else if (!_twinkle.isAnimating) {
      _twinkle.repeat();
    }
  }

  @override
  void dispose() {
    _twinkle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final days = widget.days;
    final date = intl.DateFormat('d MMMM', AppLang.locale.languageCode).format(widget.start);
    const soft = TextStyle(color: Colors.white70, fontSize: 13, height: 1.6);

    final headline = switch (days) {
      0 => t.countdownTonight,
      1 => t.countdownTomorrow,
      _ => null,
    };

    return MergeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0B1330), Color(0xFF1C2A55), Color(0xFF3B3560)],
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(painter: _SkyPainter(twinkle: _twinkle)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 54),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (headline != null)
                            Text(
                              headline,
                              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                            )
                          else ...[
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  // Arabic has its own word for two days.
                                  if (!(AppLang.isArabic && days == 2)) ...[
                                    Text(
                                      arNum(days),
                                      style: const TextStyle(
                                        color: AppColors.goldSoft,
                                        fontSize: 60,
                                        height: 1.1,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Text(
                                    t.countdownUnit(days),
                                    style: TextStyle(
                                      color: AppColors.goldSoft,
                                      fontSize: AppLang.isArabic && days == 2 ? 44 : 22,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              t.countdownTitle(arNum(widget.year)),
                              style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(
                            t.countdownDua,
                            style: soft.copyWith(color: AppColors.gold, fontWeight: FontWeight.w600),
                          ),
                          if (days > 0) Text(t.countdownDate(arNum(date)), style: soft),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    ExcludeSemantics(
                      child: CustomPaint(size: const Size.square(92), painter: _MoonPainter(widget.hijriDay)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.twinkle}) : super(repaint: twinkle);

  final Animation<double> twinkle;

  static final _stars = () {
    final random = Random(9);
    return [
      for (var i = 0; i < 46; i++)
        (
          x: random.nextDouble(),
          y: random.nextDouble() * 0.8,
          r: 0.5 + random.nextDouble() * 1.1,
          phase: random.nextDouble() * 2 * pi,
          speed: 1 + random.nextInt(2),
        ),
    ];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final s in _stars) {
      final glow = 0.5 + 0.5 * sin(twinkle.value * 2 * pi * s.speed + s.phase);
      paint.color = Colors.white.withValues(alpha: 0.12 + 0.45 * glow);
      canvas.drawCircle(Offset(s.x * size.width, s.y * size.height), s.r, paint);
    }
    _skyline(canvas, size);
  }

  /// Domes and minarets along the bottom edge.
  void _skyline(Canvas canvas, Size size) {
    final path = Path();
    final base = size.height;
    const ground = 7.0;
    path.addRect(Rect.fromLTWH(0, base - ground, size.width, ground));

    void dome(double x, double w, double h) {
      final bottom = base - ground;
      path
        ..addRect(Rect.fromLTWH(x - w / 2, bottom - h * 0.35, w, h * 0.35))
        ..moveTo(x - w / 2, bottom - h * 0.35)
        ..cubicTo(x - w * 0.55, bottom - h * 0.75, x - w * 0.12, bottom - h * 0.85, x, bottom - h)
        ..cubicTo(x + w * 0.12, bottom - h * 0.85, x + w * 0.55, bottom - h * 0.75, x + w / 2, bottom - h * 0.35)
        ..close();
    }

    void minaret(double x, double h) {
      final bottom = base - ground;
      path
        ..addRect(Rect.fromLTWH(x - 1.8, bottom - h, 3.6, h))
        ..addRect(Rect.fromLTWH(x - 3.4, bottom - h * 0.72, 6.8, 1.8))
        ..moveTo(x - 2.6, bottom - h)
        ..lineTo(x, bottom - h - 7)
        ..lineTo(x + 2.6, bottom - h)
        ..close();
    }

    final w = size.width;
    dome(w * 0.16, 40, 21);
    dome(w * 0.5, 54, 28);
    dome(w * 0.83, 38, 19);
    minaret(w * 0.07, 27);
    minaret(w * 0.27, 23);
    minaret(w * 0.39, 31);
    minaret(w * 0.61, 31);
    minaret(w * 0.73, 22);
    minaret(w * 0.94, 26);
    canvas.drawPath(path, Paint()..color = const Color(0xFF0A1026));
  }

  @override
  bool shouldRepaint(_SkyPainter oldDelegate) => false;
}

class _MoonPainter extends CustomPainter {
  _MoonPainter(this.day);

  /// Day of the lunar month, 1 to 30.
  final int day;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width * 0.36;
    // 0 at the new moon, 0.5 when full. The first crescent is kept wide enough to see.
    final phase = (day.clamp(1, 30) / 29.53).clamp(0.07, 0.96);
    final lit = (1 - cos(phase * 2 * pi)) / 2;

    canvas
      ..drawCircle(
        center,
        r * 1.7,
        Paint()
          ..shader = RadialGradient(
            colors: [
              AppColors.goldSoft.withValues(alpha: 0.12 + 0.25 * lit),
              Colors.transparent,
            ],
            stops: const [0.4, 1],
          ).createShader(Rect.fromCircle(center: center, radius: r * 1.7)),
      )
      ..drawCircle(center, r, Paint()..color = const Color(0xFF2B3763));

    // The lit limb is a half circle; the terminator is half an ellipse whose
    // width follows the phase. Waxing moons are lit on the right.
    final k = cos(phase * 2 * pi);
    final path = Path()
      ..moveTo(center.dx, center.dy - r)
      ..arcToPoint(Offset(center.dx, center.dy + r), radius: Radius.circular(r))
      ..arcToPoint(
        Offset(center.dx, center.dy - r),
        radius: Radius.elliptical(max(r * k.abs(), 0.01), r),
        clockwise: k < 0,
      )
      ..close();
    canvas.save();
    if (phase > 0.5) {
      canvas
        ..translate(center.dx * 2, 0)
        ..scale(-1, 1);
    }
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = const RadialGradient(
            center: Alignment(-0.2, -0.3),
            colors: [Color(0xFFFFF8E1), Color(0xFFE9D9A6)],
          ).createShader(Rect.fromCircle(center: center, radius: r)),
      )
      ..clipPath(path);
    final crater = Paint()..color = const Color(0x22A58B4A);
    for (final (x, y, s) in [(0.3, -0.35, 0.2), (-0.25, 0.1, 0.26), (0.38, 0.35, 0.15), (-0.05, 0.58, 0.12)]) {
      canvas.drawCircle(center + Offset(x * r, y * r), s * r, crater);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoonPainter oldDelegate) => oldDelegate.day != day;
}
