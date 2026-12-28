import 'package:flutter/material.dart';

import '../../../core/state/khatma_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

/// After missed days: how the wird changed, and the ways to make it lighter.
class PlanAdjustmentCard extends StatelessWidget {
  const PlanAdjustmentCard({super.key, required this.khatma, required this.padding});

  final KhatmaController khatma;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    if (!khatma.needsAdjusting) return const SizedBox.shrink();
    final t = context.l10n;
    final overdue = khatma.isOverdue;
    final extra = khatma.extraDays;
    final fewer = khatma.fewerKhatmas;
    return Padding(
      padding: padding,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.spa_outlined, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(t.planBehindTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              overdue
                  ? t.planOverdueBody(arNum(khatma.missedPages))
                  : t.planBehindBody(arNum(khatma.missedPages), arNum(khatma.todayTarget), arNum(khatma.usualPace)),
              style: const TextStyle(height: 1.7),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (!overdue) OutlinedButton(onPressed: khatma.acceptPace, child: Text(t.planKeepEnd)),
                if (extra > 0)
                  OutlinedButton(onPressed: khatma.addExtraDays, child: Text(t.planAddDays(extra, arNum(extra)))),
                if (fewer != null)
                  OutlinedButton(onPressed: khatma.reduceKhatmas, child: Text(t.planFewer(fewer, arNum(fewer)))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
