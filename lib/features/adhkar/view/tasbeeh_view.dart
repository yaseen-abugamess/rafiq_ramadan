import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

class TasbeehView extends StatefulWidget {
  const TasbeehView({super.key});

  @override
  State<TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<TasbeehView> {
  static const _phrases = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَٰهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
  ];
  static const _targets = [33, 100, 0];

  int _phrase = 0;
  int _target = 33;
  int _count = 0;

  void _increment() {
    setState(() => _count++);
    if (_target > 0 && _count % _target == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = _target == 0 ? 0.0 : (_count % _target) / _target;
    return Scaffold(
      appBar: AppBar(
        title: const Text('السبحة'),
        actions: [
          IconButton(
            tooltip: 'تصفير',
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() => _count = 0),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _phrases.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(_phrases[i]),
                selected: _phrase == i,
                onSelected: (_) => setState(() {
                  _phrase = i;
                  _count = 0;
                }),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<int>(
            segments: [
              for (final t in _targets)
                ButtonSegment(value: t, label: Text(t == 0 ? 'مفتوح' : arNum(t))),
            ],
            selected: {_target},
            onSelectionChanged: (s) => setState(() {
              _target = s.first;
              _count = 0;
            }),
          ),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _increment,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_phrases[_phrase], style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: ratio,
                            strokeWidth: 10,
                            color: AppColors.gold,
                            backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                          ),
                          Center(
                            child: Text(
                              arNum(_count),
                              style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'اضغط في أي مكان للتسبيح',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
