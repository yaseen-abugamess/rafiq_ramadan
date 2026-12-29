import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/widgets/app_star.dart';
import '../../../core/widgets/link_sharing.dart';

/// Opens [ShareDuaView] for a dua.
class ShareDuaButton extends StatelessWidget {
  const ShareDuaButton({super.key, required this.text, this.source = ''});

  final String text;
  final String source;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: context.l10n.shareDua,
    icon: const Icon(Icons.share_outlined, size: 20),
    onPressed: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShareDuaView(text: text, source: source),
      ),
    ),
  );
}

/// The shapes of the picture: a full screen for a status or story, or a square for chats and posts.
enum DuaPictureShape {
  status(640),
  square(360);

  const DuaPictureShape(this.height);

  static const double width = 360;
  final double height;
}

enum DuaPictureStyle {
  green([AppColors.primaryLight, AppColors.primary], Colors.white, AppColors.goldSoft),
  night([Color(0xFF1D2B52), AppColors.night], AppColors.nightInk, AppColors.gold),
  light([AppColors.paper, AppColors.goldSoft], AppColors.primary, Color(0xFF7A5E1E));

  const DuaPictureStyle(this.background, this.ink, this.accent);

  final List<Color> background;
  final Color ink;
  final Color accent;
}

/// Shows a dua as a picture, to share in a status, a story or a chat.
class ShareDuaView extends StatefulWidget {
  const ShareDuaView({super.key, required this.text, this.source = ''});

  final String text;
  final String source;

  @override
  State<ShareDuaView> createState() => _ShareDuaViewState();
}

class _ShareDuaViewState extends State<ShareDuaView> {
  final _picture = GlobalKey();
  var _shape = DuaPictureShape.status;
  var _style = DuaPictureStyle.green;
  var _sharing = false;

  Future<void> _share(BuildContext buttonContext) async {
    setState(() => _sharing = true);
    await sharePicture(buttonContext, _picture, 'dua.png');
    if (mounted) setState(() => _sharing = false);
  }

  String get _asText => [widget.text, if (widget.source.isNotEmpty) widget.source].join('\n\n');

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.shareDua)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: _picture,
                      child: DuaPicture(text: widget.text, source: widget.source, shape: _shape, style: _style),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 16,
                runSpacing: 8,
                children: [
                  SegmentedButton<DuaPictureShape>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: DuaPictureShape.status,
                        icon: const Icon(Icons.crop_portrait),
                        label: Text(t.pictureStatus),
                      ),
                      ButtonSegment(
                        value: DuaPictureShape.square,
                        icon: const Icon(Icons.crop_square),
                        label: Text(t.pictureSquare),
                      ),
                    ],
                    selected: {_shape},
                    onSelectionChanged: (s) => setState(() => _shape = s.first),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final style in DuaPictureStyle.values)
                        _StyleDot(
                          style: style,
                          label: switch (style) {
                            DuaPictureStyle.green => t.pictureGreen,
                            DuaPictureStyle.night => t.pictureNight,
                            DuaPictureStyle.light => t.pictureLight,
                          },
                          selected: style == _style,
                          onTap: () => setState(() => _style = style),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: Builder(
                  builder: (context) => FilledButton.icon(
                    onPressed: _sharing ? null : () => _share(context),
                    icon: const Icon(Icons.share),
                    label: Text(t.shareImage),
                  ),
                ),
              ),
              Builder(
                builder: (context) =>
                    TextButton(onPressed: () => shareText(context, _asText), child: Text(t.shareAsText)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StyleDot extends StatelessWidget {
  const _StyleDot({required this.style, required this.label, required this.selected, required this.onTap});

  final DuaPictureStyle style;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: IconButton(
      tooltip: label,
      onPressed: onTap,
      icon: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: style.background),
          border: Border.all(
            color: selected ? AppColors.gold : Theme.of(context).dividerColor,
            width: selected ? 3 : 1,
          ),
        ),
      ),
    ),
  );
}

/// The picture itself, the same on every phone whatever its text size.
class DuaPicture extends StatelessWidget {
  const DuaPicture({super.key, required this.text, required this.source, required this.shape, required this.style});

  final String text;
  final String source;
  final DuaPictureShape shape;
  final DuaPictureStyle style;

  @override
  Widget build(BuildContext context) {
    final tall = shape == DuaPictureShape.status;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: DuaPictureShape.width,
        height: shape.height,
        // WhatsApp and Instagram cover the top and bottom of a status with their own buttons.
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: tall ? 56 : 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: style.background),
        ),
        child: Container(
          padding: EdgeInsets.fromLTRB(18, tall ? 24 : 14, 18, tall ? 18 : 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.7), width: 1.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'IBMPlexSansArabic', height: 1.5),
            child: Column(
              children: [
                AppStar(size: tall ? 64 : 36),
                SizedBox(height: tall ? 16 : 8),
                Expanded(
                  child: Center(child: _FittedDua(text, color: style.ink)),
                ),
                if (source.isNotEmpty) ...[
                  SizedBox(height: tall ? 16 : 8),
                  Text(
                    source,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: style.accent, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ],
                SizedBox(height: tall ? 14 : 6),
                Text(context.l10n.appName, style: TextStyle(color: style.ink.withValues(alpha: 0.65), fontSize: 11.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The dua in the largest letters that fit, so that none of it is ever cut off.
class _FittedDua extends StatelessWidget {
  const _FittedDua(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final direction = Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
    TextStyle style(double size) =>
        DefaultTextStyle.of(context).style
            .merge(TextStyle(fontFamily: 'AmiriQuran', fontSize: size, height: 1.95, color: color));
    return LayoutBuilder(
      builder: (context, box) {
        var size = 30.0;
        for (; size > 4; size -= 0.5) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style(size)),
            textAlign: TextAlign.center,
            textDirection: direction,
          )..layout(maxWidth: box.maxWidth);
          final fits = painter.height <= box.maxHeight;
          painter.dispose();
          if (fits) break;
        }
        return Text(text, textDirection: direction, style: style(size));
      },
    );
  }
}
