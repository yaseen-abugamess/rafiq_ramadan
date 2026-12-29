import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/data/family_link.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/dua_notebook_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import 'share_dua_view.dart';

void openDuaNotebook(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DuaNotebookView()));

class DuaNotebookView extends StatelessWidget {
  const DuaNotebookView({super.key});

  Future<void> _edit(BuildContext context, DuaNotebookController notebook, [OwnDua? dua]) async {
    final edited = await showDialog<OwnDua>(context: context, builder: (_) => _DuaDialog(dua));
    if (edited == null) return;
    dua == null ? notebook.add(edited) : notebook.replace(dua, edited);
  }

  void _delete(BuildContext context, DuaNotebookController notebook, OwnDua dua) {
    final t = context.l10n;
    final index = notebook.remove(dua);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(t.duaDeleted),
          persist: false,
          action: SnackBarAction(label: t.undo, onPressed: () => notebook.insert(index, dua)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final notebook = AppScope.of(context).duas;
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7);
    return Scaffold(
      appBar: AppBar(title: Text(t.duaNotebook)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context, notebook),
        icon: const Icon(Icons.add),
        label: Text(t.duaAdd),
      ),
      body: ListenableBuilder(
        listenable: notebook,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100).safeBottom(context),
          children: [
            if (notebook.duas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    const Icon(Icons.edit_note, color: AppColors.gold, size: 56),
                    const SizedBox(height: 12),
                    Text(t.duaNotebookEmpty, textAlign: TextAlign.center, style: const TextStyle(height: 1.8)),
                  ],
                ),
              ),
            for (final dua in notebook.duas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
                    title: Text(dua.text, style: const TextStyle(height: 1.8, fontWeight: FontWeight.w600)),
                    subtitle: dua.person.isEmpty
                        ? null
                        : Text(t.duaFor(dua.person), style: const TextStyle(color: AppColors.gold)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Without the person's name, which stays in the notebook.
                        ShareDuaButton(text: dua.text),
                        IconButton(
                          tooltip: t.duaDelete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _delete(context, notebook, dua),
                        ),
                      ],
                    ),
                    onTap: () => _edit(context, notebook, dua),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text(t.duaNotebookPrivate, textAlign: TextAlign.center, style: muted),
          ],
        ),
      ),
    );
  }
}

class _DuaDialog extends StatefulWidget {
  const _DuaDialog(this.dua);

  final OwnDua? dua;

  @override
  State<_DuaDialog> createState() => _DuaDialogState();
}

class _DuaDialogState extends State<_DuaDialog> {
  late final _text = TextEditingController(text: widget.dua?.text);
  late final _person = TextEditingController(text: widget.dua?.person);

  @override
  void dispose() {
    _text.dispose();
    _person.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return AlertDialog(
      title: Text(widget.dua == null ? t.duaAdd : t.duaEdit),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _text,
              autofocus: true,
              minLines: 3,
              maxLines: 8,
              inputFormatters: [LengthLimitingTextInputFormatter(2000)],
              decoration: InputDecoration(labelText: t.duaText, alignLabelWithHint: true),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _person,
              inputFormatters: [LengthLimitingTextInputFormatter(FamilyLink.maxName)],
              decoration: InputDecoration(labelText: t.duaPerson),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.dialogCancel)),
        TextButton(
          onPressed: _text.text.trim().isEmpty
              ? null
              : () => Navigator.pop(context, OwnDua(text: _text.text.trim(), person: _person.text.trim())),
          child: Text(t.mosqueSave),
        ),
      ],
    );
  }
}

/// The notebook on the Today page, only while it is a time for dua.
class DuaMomentCard extends StatelessWidget {
  const DuaMomentCard({super.key, required this.moment});

  final DuaMoment moment;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final notebook = AppScope.of(context).duas;
    return ListenableBuilder(
      listenable: notebook,
      builder: (context, _) {
        final duas = notebook.duas;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => openDuaNotebook(context),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        moment == DuaMoment.iftar ? Icons.restaurant_outlined : Icons.nightlight_outlined,
                        color: AppColors.gold,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          moment == DuaMoment.iftar ? t.duaMomentIftar : t.duaMomentNight,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                  for (final dua in duas.take(3)) ...[
                    const SizedBox(height: 10),
                    Text(
                      dua.person.isEmpty ? dua.text : '${dua.text} — ${t.duaFor(dua.person)}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(height: 1.7),
                    ),
                  ],
                  if (duas.isEmpty) ...[const SizedBox(height: 8), Text(t.duaNotebookHint)],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
