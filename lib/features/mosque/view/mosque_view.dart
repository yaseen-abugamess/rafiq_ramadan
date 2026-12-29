import 'package:flutter/material.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/data/mosque_link.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/prayer_controller.dart';
import '../../../core/state/reminder_settings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/widgets/link_sharing.dart';
import '../../reminders/view/reminders_view.dart';
import '../../today/view/location_update.dart';
import 'mosque_screen_view.dart';

void openMosque(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const MosqueView()));

/// Shows what a mosque link holds and sets the times only once the user agrees.
Future<void> openMosqueLink(NavigatorState navigator, ReminderSettings reminders, String text) async {
  final t = navigator.context.l10n;
  final messenger = ScaffoldMessenger.of(navigator.context);
  final link = MosqueLink.parse(text);
  if (link == null) {
    messenger.showSnackBar(SnackBar(content: Text(t.mosqueBadLink)));
    return;
  }
  final accepted = await showDialog<bool>(
    context: navigator.context,
    builder: (context) => AlertDialog(
      title: Text(t.mosqueApplyTitle(link.name.isEmpty ? t.mosqueUnnamed : link.name)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [_MosqueTimes(link), const SizedBox(height: 14), Text(t.mosqueApplyBody)],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.dialogCancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(t.mosqueApply)),
      ],
    ),
  );
  if (accepted != true) return;
  reminders.applyMosque(link);
  messenger.showSnackBar(SnackBar(content: Text(t.mosqueApplied)));
}

class MosqueView extends StatelessWidget {
  const MosqueView({super.key});

  Future<void> _rename(BuildContext context, ReminderSettings reminders) async {
    final t = context.l10n;
    final name = await askText(
      context,
      title: t.mosqueName,
      hint: t.mosqueNameHint,
      action: t.mosqueSave,
      initial: reminders.mosqueName,
    );
    if (name != null) reminders.setMosqueName(name);
  }

  Future<void> _paste(BuildContext context) async {
    final t = context.l10n;
    final text = await askText(context, title: t.familyPaste, hint: t.familyPasteHint, action: t.familyOpen, lines: 4);
    if (text == null || text.isEmpty || !context.mounted) return;
    await openMosqueLink(Navigator.of(context), AppScope.read(context).reminders, text);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scope = AppScope.of(context);
    final reminders = scope.reminders;
    final prayer = scope.prayer;
    const bold = TextStyle(fontWeight: FontWeight.w700);
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7);

    return Scaffold(
      appBar: AppBar(title: Text(t.myMosque)),
      body: ListenableBuilder(
        listenable: Listenable.merge([reminders, prayer]),
        builder: (context, _) {
          final mosque = reminders.mosque;
          final name = mosque.name;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32).safeBottom(context),
            children: [
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.mosque_outlined, color: AppColors.gold),
                      title: Text(name.isEmpty ? t.mosqueNameAdd : name, style: bold),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _rename(context, reminders),
                    ),
                    Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: _MosqueTimes(mosque)),
                    TextButton.icon(
                      onPressed: () => openReminders(context),
                      icon: const Icon(Icons.schedule),
                      label: Text(t.mosqueEditTimes),
                    ),
                    const SizedBox(height: 4),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(t.mosqueScreen, style: bold),
                      Text(t.mosqueScreenHint, style: small),
                      const SizedBox(height: 12),
                      if (!prayer.hasLocation) ...[
                        Text(t.mosqueScreenNoLocation, style: TextStyle(color: theme.colorScheme.error)),
                        const SizedBox(height: 8),
                        const LocationButton(),
                        const SizedBox(height: 8),
                      ],
                      FilledButton.icon(
                        onPressed: () =>
                            Navigator.of(context)
                                .push(MaterialPageRoute<void>(builder: (_) => const MosqueScreenView())),
                        icon: const Icon(Icons.tv),
                        label: Text(t.mosqueScreenOpen),
                      ),
                      const SizedBox(height: 8),
                      Text(t.mosqueScreenTips, style: small),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(t.mosqueShare, style: bold),
                      Text(t.mosqueShareHint, textAlign: TextAlign.center, style: small),
                      const SizedBox(height: 12),
                      ShareLink(url: mosque.url, message: t.mosqueShareMessage(name.isEmpty ? t.mosqueUnnamed : name)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _paste(context),
                icon: const Icon(Icons.link),
                label: Text(t.familyPaste),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The five iqama delays and the Friday time, one a line.
class _MosqueTimes extends StatelessWidget {
  const _MosqueTimes(this.mosque);

  final MosqueLink mosque;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final friday = mosque.friday;
    final rows = [
      for (final (i, p) in Prayer.obligatory.indexed) (p.label, t.mosqueAfterAdhan(arNum(mosque.iqama[i]))),
      (
        t.prayerJumuah,
        friday == null ? t.mosqueFridayDhuhr : formatTime(DateTime(2000, 1, 1, friday ~/ 60, friday % 60)),
      ),
    ];
    return Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Text(label),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
