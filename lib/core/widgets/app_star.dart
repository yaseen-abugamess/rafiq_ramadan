import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The app's eight-pointed star and crescent.
class AppStar extends StatelessWidget {
  const AppStar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: _StarPainter()),
  );
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawPath(_star(c, r), Paint()..color = AppColors.gold);
    canvas.drawPath(_star(c, r * 0.86), Paint()..color = AppColors.primary);
    final moon = r * 0.42;
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: moon)),
      Path()..addOval(Rect.fromCircle(center: c.translate(moon * 0.38, -moon * 0.16), radius: moon * 0.84)),
    );
    canvas.drawPath(crescent, Paint()..color = AppColors.cream);
  }

  Path _star(Offset c, double r) {
    Path square(double turn) => Path()
      ..addPolygon([
        for (var i = 0; i < 4; i++) c + Offset.fromDirection(turn + math.pi / 4 + i * math.pi / 2, r),
      ], true);
    return Path.combine(PathOperation.union, square(0), square(math.pi / 4));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
