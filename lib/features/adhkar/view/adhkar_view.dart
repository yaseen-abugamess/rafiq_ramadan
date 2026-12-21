import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../data/adhkar_data.dart';
import 'dhikr_list_view.dart';
import 'tasbeeh_view.dart';

class AdhkarView extends StatelessWidget {
  const AdhkarView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار والأدعية')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (final c in adhkarCategories) ...[
            _CategoryTile(
              icon: c.icon,
              title: c.title,
              subtitle: '${arNum(c.items.length)} أذكار',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => DhikrListView(category: c)),
              ),
            ),
            const SizedBox(height: 10),
          ],
          _CategoryTile(
            icon: Icons.touch_app_outlined,
            title: 'السبحة',
            subtitle: 'عدّاد للتسبيح',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const TasbeehView()),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'جميع الأذكار والأدعية من القرآن الكريم أو السنة الصحيحة مع ذكر مصدرها.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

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
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
