import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/utils/hijri_date.dart';

/// Shows the completion card and shares it as a picture.
class CompletionCardView extends StatefulWidget {
  const CompletionCardView({super.key, required this.dedication, this.family = false});

  final String dedication;
  final bool family;

  @override
  State<CompletionCardView> createState() => _CompletionCardViewState();
}

class _CompletionCardViewState extends State<CompletionCardView> {
  final _card = GlobalKey();
  bool _sharing = false;

  Future<void> _share(BuildContext buttonContext) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.shareFailed;
    final button = buttonContext.findRenderObject()! as RenderBox;
    setState(() => _sharing = true);
    try {
      final boundary = _card.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes!.buffer.asUint8List(), mimeType: 'image/png')],
          fileNameOverrides: ['khatma.png'],
          sharePositionOrigin: button.localToGlobal(Offset.zero) & button.size,
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.completionCard)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _card,
                      child: CompletionCard(
                        dedication: widget.dedication,
                        family: widget.family,
                        date: HijriDate(AppScope.read(context).settings.hijriOffset).label,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: Builder(
                  builder: (context) => FilledButton.icon(
                    onPressed: _sharing ? null : () => _share(context),
                    icon: const Icon(Icons.ios_share),
                    label: Text(t.shareImage),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A fixed 4:5 picture, the same on every phone whatever its text size.
class CompletionCard extends StatelessWidget {
  const CompletionCard({super.key, required this.dedication, required this.date, this.family = false});

  final String dedication;
  final String date;
  final bool family;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget text(String value, double size, Color color, {FontWeight weight = FontWeight.w600, int lines = 2}) => Text(
      value,
      textAlign: TextAlign.center,
      maxLines: lines,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: color, fontSize: size, fontWeight: weight, height: 1.5),
    );
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: 360,
        height: 450,
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [AppColors.primaryLight, AppColors.primary],
          ),
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(fontFamily: 'IBMPlexSansArabic'),
            child: Column(
              children: [
                const SizedBox.square(dimension: 84, child: CustomPaint(painter: _StarPainter())),
                const SizedBox(height: 14),
                if (family) text(t.cardFamily, 14, AppColors.goldSoft, lines: 1),
                text(t.cardTitle, 21, Colors.white, weight: FontWeight.w700),
                const Spacer(),
                if (dedication.isNotEmpty) ...[
                  text(t.cardDedicatedTo, 14, Colors.white70, weight: FontWeight.w500, lines: 1),
                  text(dedication, 25, AppColors.gold, weight: FontWeight.w700),
                  const Spacer(),
                ],
                text(t.cardDua, 15, Colors.white, weight: FontWeight.w500),
                const Spacer(),
                text('${t.appName}  •  $date', 11.5, Colors.white60, weight: FontWeight.w500, lines: 1),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's eight-pointed star and crescent.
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
