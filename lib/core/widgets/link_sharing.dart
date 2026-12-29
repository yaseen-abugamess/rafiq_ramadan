import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../data/family_link.dart';
import '../utils/arabic.dart';

/// A link as a QR code, with a button that sends it in a message.
class ShareLink extends StatelessWidget {
  const ShareLink({super.key, required this.url, required this.message});

  final String url;
  final String message;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Always dark on white, so cameras can read it in dark mode too.
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(12),
          child: QrImageView(data: url, size: 230, padding: EdgeInsets.zero),
        ),
        const SizedBox(height: 12),
        Text(t.familyScan, textAlign: TextAlign.center),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: Builder(
            builder: (context) => FilledButton.icon(
              onPressed: () => shareText(context, '$message\n$url'),
              icon: const Icon(Icons.send_outlined),
              label: Text(t.familySendLink),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> shareText(BuildContext context, String text) => _share(context, () async => ShareParams(text: text));

/// Shares what the [RepaintBoundary] at [picture] shows, as an image 1080 pixels wide.
Future<void> sharePicture(BuildContext context, GlobalKey picture, String fileName) => _share(context, () async {
  final boundary = picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return ShareParams(
    files: [XFile.fromData(bytes!.buffer.asUint8List(), mimeType: 'image/png')],
    fileNameOverrides: [fileName],
  );
});

/// Opens the share sheet, from the widget of [context] on an iPad.
Future<void> _share(BuildContext context, Future<ShareParams> Function() content) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.shareFailed;
  final box = context.findRenderObject()! as RenderBox;
  final origin = box.localToGlobal(Offset.zero) & box.size;
  try {
    final params = await content();
    await SharePlus.instance.share(
      ShareParams(
        text: params.text,
        files: params.files,
        fileNameOverrides: params.fileNameOverrides,
        sharePositionOrigin: origin,
      ),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

Future<String?> askText(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
  String? label,
  String? quickAnswer,
  Set<String> suggestions = const {},
  bool required = false,
  int lines = 1,
  String initial = '',
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    hint: hint,
    action: action,
    label: label,
    answers: [?quickAnswer, ...suggestions],
    required: required,
    lines: lines,
    initial: initial,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.hint,
    required this.action,
    required this.label,
    required this.answers,
    required this.required,
    required this.lines,
    required this.initial,
  });

  final String title;
  final String hint;
  final String action;
  final String? label;
  final List<String> answers;
  final bool required;
  final int lines;
  final String initial;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _text.text.trim();
    if (widget.required && value.isEmpty) return;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.label != null) ...[Text(widget.label!), const SizedBox(height: 8)],
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 1,
              maxLines: widget.lines,
              inputFormatters: [if (widget.lines == 1) LengthLimitingTextInputFormatter(FamilyLink.maxName)],
              decoration: InputDecoration(hintText: widget.hint),
              onSubmitted: (_) => _submit(),
            ),
            if (widget.answers.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  for (final a in widget.answers)
                    ActionChip(label: Text(a), onPressed: () => Navigator.pop(context, a)),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.dialogCancel)),
        TextButton(onPressed: _submit, child: Text(widget.action)),
      ],
    );
  }
}
