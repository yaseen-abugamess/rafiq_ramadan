import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic.dart';
import '../../duas/view/share_dua_view.dart';
import '../data/adhkar_data.dart';
import '../data/adhkar_l10n.dart';

class DhikrListView extends StatefulWidget {
  const DhikrListView({super.key, required this.category});

  final AdhkarCategory category;

  @override
  State<DhikrListView> createState() => _DhikrListViewState();
}

class _DhikrListViewState extends State<DhikrListView> {
  late final List<int> _remaining = widget.category.items.map((e) => e.count).toList();

  void _tap(int i) {
    if (_remaining[i] == 0) return;
    HapticFeedback.lightImpact();
    setState(() => _remaining[i]--);
    if (_remaining[i] == 0) HapticFeedback.mediumImpact();
  }

  void _copy(Dhikr d) {
    Clipboard.setData(ClipboardData(text: '${d.text}\n\n${d.localizedSource}'));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.copied)));
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.category.items;
    final t = context.l10n;
    final headers = <int, Widget>{};
    if (widget.category.sections.isEmpty) {
      headers[items.indexWhere((d) => d.isGeneral)] = _Header(t.generalDuas, hint: t.generalDuasHint);
    } else {
      var start = 0;
      for (final section in widget.category.sections) {
        headers[start] = _Header(section.localizedTitle(t));
        start += section.items.length;
      }
    }
    final done = _remaining.where((e) => e == 0).length;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.localizedTitle(t)),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: done / items.length,
            minHeight: 3,
            color: AppColors.gold,
            backgroundColor: Colors.transparent,
          ),
        ),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32).safeBottom(context),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, i) {
          final card = _DhikrCard(
            dhikr: items[i],
            remaining: _remaining[i],
            onTap: () => _tap(i),
            onLongPress: () => _copy(items[i]),
          );
          final header = headers[i];
          if (header == null) return card;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [header, card]);
        },
      ),
    );
  }
}

/// Separates the general duas from those of the Quran and the Sunnah, or the
/// sections of a list that gathers several.
class _Header extends StatelessWidget {
  const _Header(this.title, {this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          if (hint != null) ...[
            const SizedBox(height: 2),
            Text(hint!, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ],
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({required this.dhikr, required this.remaining, required this.onTap, required this.onLongPress});

  final Dhikr dhikr;
  final int remaining;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fontSize = AppScope.of(context).settings.fontSize;
    final finished = remaining == 0;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: finished ? 0.45 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (dhikr.localizedNote != null) ...[
                  Text(
                    dhikr.localizedNote!,
                    style: theme.textTheme.labelLarge?.copyWith(color: AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  dhikr.text,
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                  style: AppTheme.quran(context, size: fontSize - 4).copyWith(height: 1.9),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dhikr.localizedSource,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                    ShareDuaButton(text: dhikr.text, source: dhikr.localizedSource),
                    const SizedBox(width: 4),
                    _CountBadge(remaining: remaining, total: dhikr.count),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.remaining, required this.total});

  final int remaining;
  final int total;

  @override
  Widget build(BuildContext context) {
    final finished = remaining == 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: finished ? AppColors.gold : AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(30),
      ),
      child: finished
          ? const Icon(Icons.check, size: 18, color: Colors.white)
          : Text(
              total == 1 ? context.l10n.once : arNum(remaining),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
    );
  }
}
