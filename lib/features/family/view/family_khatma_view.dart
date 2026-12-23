import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/family_link.dart';
import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/family_khatma_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../khatma/view/completion_card.dart';
import '../../mushaf/view/surah_list_view.dart';

String _title(BuildContext context, FamilyKhatma khatma) =>
    khatma.dedication.isEmpty ? context.l10n.familyUnnamed : context.l10n.familyFor(khatma.dedication);

String _juzList(Iterable<int> juz) => (juz.toList()..sort()).map(arNum).join(AppLang.isRtl ? '، ' : ', ');

/// Opens a link or a pasted message, then shows the khatma it belongs to.
void openFamilyLink(NavigatorState navigator, FamilyKhatmaController family, String text) {
  final t = navigator.context.l10n;
  final messenger = ScaffoldMessenger.of(navigator.context);
  final link = FamilyLink.parse(text);
  if (link == null) {
    messenger.showSnackBar(SnackBar(content: Text(t.familyBadLink)));
    return;
  }
  final result = family.open(link);
  final message = switch (result) {
    FamilyLinkResult.joined => t.familyJoined,
    FamilyLinkResult.marked => t.familyMarked,
    FamilyLinkResult.unknownKhatma => t.familyUnknown,
    FamilyLinkResult.ownInvite => t.familyOwnInvite,
  };
  messenger.showSnackBar(SnackBar(content: Text(message)));
  if (result != FamilyLinkResult.unknownKhatma) {
    navigator.push(MaterialPageRoute(builder: (_) => FamilyKhatmaDetailView(id: link.khatmaId)));
  }
}

class FamilyKhatmaListView extends StatelessWidget {
  const FamilyKhatmaListView({super.key});

  Future<void> _create(BuildContext context) async {
    final t = context.l10n;
    final name = await _askText(
      context,
      title: t.familyNew,
      hint: t.dedicateHint,
      label: t.dedicateLabel,
      action: t.familyCreate,
    );
    if (name == null || !context.mounted) return;
    final khatma = AppScope.read(context).family.create(name);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => FamilyKhatmaDetailView(id: khatma.id)));
  }

  Future<void> _paste(BuildContext context) async {
    final t = context.l10n;
    final text = await _askText(context, title: t.familyPaste, hint: t.familyPasteHint, action: t.familyOpen, lines: 4);
    if (text == null || text.isEmpty || !context.mounted) return;
    openFamilyLink(Navigator.of(context), AppScope.read(context).family, text);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final family = AppScope.of(context).family;
    return Scaffold(
      appBar: AppBar(title: Text(t.familyKhatma)),
      body: ListenableBuilder(
        listenable: family,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Text(t.familyIntro, style: const TextStyle(height: 1.6)),
            const SizedBox(height: 16),
            for (final k in family.khatmas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Icon(k.isFinished ? Icons.check_circle : Icons.groups, color: AppColors.gold, size: 30),
                    title: Text(_title(context, k), style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(t.familyProgress(arNum(k.doneCount), arNum(k.total))),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute(builder: (_) => FamilyKhatmaDetailView(id: k.id))),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(onPressed: () => _create(context), icon: const Icon(Icons.add), label: Text(t.familyNew)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _paste(context),
              icon: const Icon(Icons.link),
              label: Text(t.familyPaste),
            ),
          ],
        ),
      ),
    );
  }
}

class FamilyKhatmaDetailView extends StatefulWidget {
  const FamilyKhatmaDetailView({super.key, required this.id});

  final String id;

  @override
  State<FamilyKhatmaDetailView> createState() => _FamilyKhatmaDetailViewState();
}

class _FamilyKhatmaDetailViewState extends State<FamilyKhatmaDetailView> {
  final Set<int> _picked = {};

  FamilyKhatmaController get _family => AppScope.read(context).family;

  Future<void> _assign(FamilyKhatma khatma) async {
    final t = context.l10n;
    final name = await _askText(
      context,
      title: t.familyAssign,
      hint: t.familyReaderName,
      action: t.familyAssignAction,
      required: true,
      quickAnswer: t.familyMe,
      suggestions: {
        for (final j in khatma.juz.values)
          if (j.reader.isNotEmpty) j.reader,
      },
    );
    if (name == null || !mounted) return;
    final reader = name == t.familyMe ? '' : FamilyLink.cleanName(name);
    _family.assign(khatma, {..._picked}, reader);
    setState(_picked.clear);
    if (reader.isNotEmpty) _invite(khatma, reader);
  }

  void _invite(FamilyKhatma khatma, String reader) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _InviteSheet(khatma: khatma, reader: reader, link: _family.inviteFor(khatma, reader)),
    );
  }

  void _openJuz(FamilyKhatma khatma, int juz) {
    final t = context.l10n;
    final entry = khatma.juz[juz]!;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${t.juzN(arNum(juz))} • ${entry.reader.isEmpty ? t.familyMe : entry.reader}',
              style: Theme.of(sheet).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(t.familyRead),
              onTap: () {
                Navigator.pop(sheet);
                openMushaf(context, QuranRepository.juzStartPages[juz - 1]);
              },
            ),
            ListTile(
              leading: Icon(entry.done ? Icons.undo : Icons.check_circle_outline, color: AppColors.gold),
              title: Text(entry.done ? t.familyMarkNotDone : t.familyMarkDone),
              onTap: () {
                Navigator.pop(sheet);
                _family.setDone(khatma, juz, !entry.done);
              },
            ),
            if (khatma.organizer)
              ListTile(
                leading: const Icon(Icons.person_remove_outlined),
                title: Text(t.familyUnassign),
                onTap: () {
                  Navigator.pop(sheet);
                  _family.unassign(khatma, juz);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete(FamilyKhatma khatma) async {
    final t = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(t.familyDelete),
        content: Text(t.familyDeleteBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(t.dialogCancel)),
          TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(t.familyDelete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    Navigator.of(context).pop();
    _family.delete(khatma);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: AppScope.of(context).family,
      builder: (context, _) {
        final khatma = _family.byId(widget.id);
        if (khatma == null) return const Scaffold();
        final shown = khatma.organizer ? [for (var j = 1; j <= 30; j++) j] : (khatma.juz.keys.toList()..sort());
        final readers = {
          for (final j in khatma.juz.values)
            if (j.reader.isNotEmpty) j.reader,
        };
        return Scaffold(
          appBar: AppBar(
            title: Text(t.familyKhatma),
            actions: [
              IconButton(
                tooltip: t.familyDelete,
                onPressed: () => _delete(khatma),
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ),
          bottomNavigationBar: _picked.isEmpty
              ? null
              : SafeArea(
                  minimum: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                  child: FilledButton.icon(
                    onPressed: () => _assign(khatma),
                    icon: const Icon(Icons.person_add_alt),
                    label: Text('${t.familyAssign} (${_juzList(_picked)})', overflow: TextOverflow.ellipsis),
                  ),
                ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Text(
                _title(context, khatma),
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: khatma.total == 0 ? 0 : khatma.doneCount / khatma.total,
                  minHeight: 8,
                  color: AppColors.gold,
                  backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                ),
              ),
              const SizedBox(height: 8),
              Text(t.familyProgress(arNum(khatma.doneCount), arNum(khatma.total)), textAlign: TextAlign.center),
              const SizedBox(height: 18),
              if (khatma.organizer && khatma.juz.length < 30) ...[
                Text(
                  t.familyPick,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
              ],
              GridView.extent(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                maxCrossAxisExtent: 74,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [
                  for (final j in shown)
                    _JuzTile(
                      juz: j,
                      entry: khatma.juz[j],
                      picked: _picked.contains(j),
                      onTap: () => khatma.juz[j] == null
                          ? setState(() => _picked.contains(j) ? _picked.remove(j) : _picked.add(j))
                          : _openJuz(khatma, j),
                    ),
                ],
              ),
              if (readers.isNotEmpty) ...[
                const SizedBox(height: 22),
                Text(t.familyReaders, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                for (final r in readers)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.person_outline, color: AppColors.gold),
                    title: Text(r),
                    subtitle: Text(t.juzN(_juzList(khatma.juzOf(r)))),
                    trailing: IconButton(
                      tooltip: t.familySendShare,
                      onPressed: () => _invite(khatma, r),
                      icon: const Icon(Icons.qr_code_2),
                    ),
                    onTap: () => _invite(khatma, r),
                  ),
              ],
              if (!khatma.organizer && khatma.doneCount > 0) ...[
                const SizedBox(height: 22),
                Builder(
                  builder: (context) => FilledButton.icon(
                    onPressed: () {
                      final link = _family.doneLink(khatma);
                      _shareText(context, '${t.familyDoneMessage(_juzList(link.juz))}\n${link.url}');
                    },
                    icon: const Icon(Icons.send_outlined),
                    label: Text(t.familyTellOrganizer),
                  ),
                ),
              ],
              if (khatma.organizer && khatma.isFinished) ...[
                const SizedBox(height: 22),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CompletionCardView(dedication: khatma.dedication, family: true)),
                  ),
                  icon: const Icon(Icons.celebration_outlined),
                  label: Text(t.completionCard),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _JuzTile extends StatelessWidget {
  const _JuzTile({required this.juz, required this.entry, required this.picked, required this.onTap});

  final int juz;
  final FamilyJuz? entry;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final done = entry?.done ?? false;
    final reader = entry == null ? null : (entry!.reader.isEmpty ? t.familyMe : entry!.reader);
    final onFill = done || picked;
    return Semantics(
      button: true,
      selected: picked,
      label: [t.juzN(arNum(juz)), ?reader, if (done) t.familyMarkDone].join('، '),
      excludeSemantics: true,
      child: Material(
        color: done
            ? AppColors.gold
            : picked
            ? AppColors.primaryLight
            : AppColors.gold.withValues(alpha: entry == null ? 0.06 : 0.22),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    arNum(juz),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: done
                          ? AppColors.primary
                          : onFill
                          ? Colors.white
                          : null,
                    ),
                  ),
                  if (done)
                    const Icon(Icons.check, size: 16, color: AppColors.primary)
                  else if (reader != null)
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 64),
                      child: Text(
                        reader,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InviteSheet extends StatelessWidget {
  const _InviteSheet({required this.khatma, required this.reader, required this.link});

  final FamilyKhatma khatma;
  final String reader;
  final FamilyLink link;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final juz = _juzList(link.juz);
    final message = khatma.dedication.isEmpty
        ? t.familyInviteMessage(juz)
        : t.familyInviteMessageFor(khatma.dedication, juz);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$reader • ${t.juzN(juz)}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            // Always dark on white, so cameras can read it in dark mode too.
            Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(12),
              child: QrImageView(data: link.url, size: 230, padding: EdgeInsets.zero),
            ),
            const SizedBox(height: 12),
            Text(t.familyScan, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: Builder(
                builder: (context) => FilledButton.icon(
                  onPressed: () => _shareText(context, '$message\n${link.url}'),
                  icon: const Icon(Icons.send_outlined),
                  label: Text(t.familySendLink),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _shareText(BuildContext context, String text) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = context.l10n.shareFailed;
  final box = context.findRenderObject()! as RenderBox;
  try {
    await SharePlus.instance.share(
      ShareParams(text: text, sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size),
    );
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(failed)));
  }
}

Future<String?> _askText(
  BuildContext context, {
  required String title,
  required String hint,
  required String action,
  String? label,
  String? quickAnswer,
  Set<String> suggestions = const {},
  bool required = false,
  int lines = 1,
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
  });

  final String title;
  final String hint;
  final String action;
  final String? label;
  final List<String> answers;
  final bool required;
  final int lines;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _text = TextEditingController();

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
