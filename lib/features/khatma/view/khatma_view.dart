import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/khatma_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/utils/hijri_date.dart';
import '../../mushaf/view/surah_list_view.dart';

class KhatmaView extends StatelessWidget {
  const KhatmaView({super.key});

  @override
  Widget build(BuildContext context) {
    final khatma = AppScope.of(context).khatma;
    return Scaffold(
      appBar: AppBar(title: const Text('ختمتي')),
      body: ListenableBuilder(
        listenable: khatma,
        builder: (context, _) =>
            khatma.isActive ? _KhatmaProgress(khatma: khatma) : const _KhatmaSetup(),
      ),
    );
  }
}

class _KhatmaSetup extends StatefulWidget {
  const _KhatmaSetup();

  @override
  State<_KhatmaSetup> createState() => _KhatmaSetupState();
}

class _KhatmaSetupState extends State<_KhatmaSetup> {
  int _count = 1;
  int _days = 30;
  bool _fromRamadan = true;
  final _dedication = TextEditingController();

  @override
  void dispose() {
    _dedication.dispose();
    super.dispose();
  }

  DateTime _startDate(int hijriOffset) {
    if (!_fromRamadan) return dateOnly(DateTime.now());
    return dateOnly(HijriDate.nextRamadanStart(hijriOffset));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = AppScope.of(context);
    final start = _startDate(scope.settings.hijriOffset);
    final pagesPerDay = (604 * _count / _days).ceil();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Text('خطّط ختمتك في رمضان', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'نقسّم لك المصحف على أيام الشهر، وإن فاتك يوم نعيد توزيع الباقي تلقائياً.',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 24),
        _Label('عدد الختمات'),
        SegmentedButton<int>(
          segments: [for (final c in [1, 2, 3]) ButtonSegment(value: c, label: Text(arNum(c)))],
          selected: {_count},
          onSelectionChanged: (s) => setState(() => _count = s.first),
        ),
        const SizedBox(height: 20),
        _Label('مدة الخطة'),
        SegmentedButton<int>(
          segments: [
            ButtonSegment(value: 29, label: Text('${arNum(29)} يوماً')),
            ButtonSegment(value: 30, label: Text('${arNum(30)} يوماً')),
          ],
          selected: {_days},
          onSelectionChanged: (s) => setState(() => _days = s.first),
        ),
        const SizedBox(height: 20),
        _Label('تبدأ'),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('أول رمضان')),
            ButtonSegment(value: false, label: Text('من اليوم')),
          ],
          selected: {_fromRamadan},
          onSelectionChanged: (s) => setState(() => _fromRamadan = s.first),
        ),
        const SizedBox(height: 6),
        Text(
          'تاريخ البدء: ${arNum(start.day)}/${arNum(start.month)}/${arNum(start.year)}',
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        _Label('أهدِ ثواب الختمة (اختياري)'),
        TextField(
          controller: _dedication,
          decoration: InputDecoration(
            hintText: 'مثال: والدي رحمه الله',
            prefixIcon: const Icon(Icons.spa_outlined),
            filled: true,
            fillColor: theme.colorScheme.surface,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_stories, color: AppColors.gold),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'وِردك اليومي: ${arNum(pagesPerDay)} صفحة تقريباً (${arNum((pagesPerDay / 20).toStringAsFixed(1))} جزء)',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => scope.khatma.start(KhatmaPlan(
            count: _count,
            days: _days,
            startDate: start,
            dedication: _dedication.text.trim(),
          )),
          child: const Text('ابدأ الخطة'),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
    );
  }
}

class _KhatmaProgress extends StatelessWidget {
  const _KhatmaProgress({required this.khatma});

  final KhatmaController khatma;

  Future<void> _confirmReset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إلغاء الخطة؟'),
        content: const Text('سيتم حذف تقدّمك في هذه الختمة.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('تراجع')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('إلغاء الخطة')),
        ],
      ),
    );
    if (ok == true) khatma.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plan = khatma.plan!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (plan.dedication.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold),
            ),
            child: Text(
              'ختمة مهداة إلى: ${plan.dedication}\nاللهم اجعل ثوابها في ميزان حسناته',
              textAlign: TextAlign.center,
              style: const TextStyle(height: 1.7, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 20),
        ],
        Center(
          child: SizedBox(
            width: 190,
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: khatma.overallRatio,
                  strokeWidth: 12,
                  strokeCap: StrokeCap.round,
                  color: AppColors.gold,
                  backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${arNum((khatma.overallRatio * 100).floor())}٪',
                        style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text('${arNum(khatma.progress)} من ${arNum(plan.totalPages)} صفحة'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            _Stat(label: 'الأيام المتبقية', value: arNum(khatma.notStartedYet ? plan.days : khatma.daysLeft)),
            const SizedBox(width: 10),
            _Stat(label: 'الختمات المكتملة', value: '${arNum(khatma.completedKhatmas)}/${arNum(plan.count)}'),
            const SizedBox(width: 10),
            _Stat(label: 'ورد اليوم', value: '${arNum(khatma.todayTarget)} ص'),
          ],
        ),
        const SizedBox(height: 20),
        if (khatma.isFinished)
          _Message(
            icon: Icons.celebration_outlined,
            text: 'تقبّل الله منك! أتممت خطتك.\nدعاء ختم القرآن من أعظم مواطن الإجابة فأكثر من الدعاء.',
          )
        else if (khatma.notStartedYet)
          _Message(
            icon: Icons.hourglass_top,
            text: 'تبدأ الخطة بعد ${arNum(-khatma.dayIndex)} يوم. يمكنك القراءة متى شئت.',
          )
        else ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('وِرد اليوم', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('من صفحة ${arNum(khatma.todayFromPage)} إلى صفحة ${arNum(khatma.todayToPage)}'),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: khatma.todayRatio,
                      minHeight: 8,
                      color: AppColors.gold,
                      backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => openMushaf(context, khatma.nextPage),
                    icon: const Icon(Icons.menu_book),
                    label: const Text('تابع القراءة'),
                  ),
                  const SizedBox(height: 8),
                  if (khatma.todayRatio < 1)
                    OutlinedButton(
                      onPressed: khatma.markTodayDone,
                      child: const Text('قرأت ورد اليوم من مصحف آخر'),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 24),
        TextButton(
          onPressed: () => _confirmReset(context),
          child: Text('إلغاء الخطة', style: TextStyle(color: theme.colorScheme.error)),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(label, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, color: AppColors.gold, size: 32),
            const SizedBox(width: 14),
            Expanded(child: Text(text, style: const TextStyle(height: 1.7))),
          ],
        ),
      ),
    );
  }
}
