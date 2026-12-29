import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../duas/view/dua_notebook_view.dart';
import '../data/adhkar_data.dart';
import 'dhikr_list_view.dart';
import 'tasbeeh_view.dart';
import '../data/adhkar_l10n.dart';

List<AdhkarCategory> _of(AdhkarGroup group) => adhkarCategories.where((c) => c.group == group).toList();

void _open(BuildContext context, AdhkarCategory category) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DhikrListView(category: category)));

class AdhkarView extends StatelessWidget {
  const AdhkarView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.adhkarTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _CategoryTile(
            icon: Icons.edit_note,
            title: t.duaNotebook,
            subtitle: t.duaNotebookHint,
            onTap: () => openDuaNotebook(context),
          ),
          _SectionTitle(t.adhkarDaily),
          for (final c in _of(AdhkarGroup.daily)) ...[
            _CategoryTile(
              icon: c.icon,
              title: c.localizedTitle(t),
              subtitle: t.adhkarCount(c.items.length, arNum(c.items.length)),
              onTap: () => _open(context, c),
            ),
            const SizedBox(height: 10),
          ],
          _SectionTitle(t.duasByNeed),
          _CategoryTile(
            icon: allDuas.icon,
            title: allDuas.localizedTitle(t),
            subtitle: t.duaCount(allDuas.items.length, arNum(allDuas.items.length)),
            onTap: () => _open(context, allDuas),
          ),
          const SizedBox(height: 10),
          _NeedGrid(categories: _of(AdhkarGroup.need)),
          _SectionTitle(t.duasCollected),
          for (final c in _of(AdhkarGroup.collected)) ...[
            _CategoryTile(
              icon: c.icon,
              title: c.localizedTitle(t),
              subtitle: t.duaCount(c.items.length, arNum(c.items.length)),
              onTap: () => _open(context, c),
            ),
            const SizedBox(height: 10),
          ],
          _CategoryTile(
            icon: Icons.touch_app_outlined,
            title: t.tasbeeh,
            subtitle: t.tasbeehHint,
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasbeehView())),
          ),
          const SizedBox(height: 20),
          Text(
            t.adhkarFooter,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
    ),
  );
}

/// Two cards a row, both as tall as the taller one.
class _NeedGrid extends StatelessWidget {
  const _NeedGrid({required this.categories});

  final List<AdhkarCategory> categories;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < categories.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _NeedCard(category: categories[i])),
                  if (i + 1 < categories.length) ...[
                    const SizedBox(width: 10),
                    Expanded(child: _NeedCard(category: categories[i + 1])),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _NeedCard extends StatelessWidget {
  const _NeedCard({required this.category});

  final AdhkarCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.l10n;
    final count = category.items.length;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, category),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CategoryIcon(category.icon),
              const SizedBox(height: 10),
              Text(
                category.localizedTitle(t),
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                t.duaCount(count, arNum(count)),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryIcon extends StatelessWidget {
  const _CategoryIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(color: AppColors.gold.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
    child: Icon(icon, color: Theme.of(context).colorScheme.primary),
  );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: _CategoryIcon(icon),
        title: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
