import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/tasbeeh_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';

class TasbeehView extends StatefulWidget {
  const TasbeehView({super.key});

  @override
  State<TasbeehView> createState() => _TasbeehViewState();
}

class _TasbeehViewState extends State<TasbeehView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
  String? _banner;
  Timer? _bannerTimer;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
  }

  @override
  void dispose() {
    WakelockPlus.disable().catchError((_) {});
    _bannerTimer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _buzz(int times, {bool strong = true}) async {
    for (var i = 0; i < times; i++) {
      if (i > 0) await Future<void>.delayed(const Duration(milliseconds: 160));
      if (strong) {
        await HapticFeedback.vibrate();
        await HapticFeedback.heavyImpact();
      } else {
        await HapticFeedback.mediumImpact();
      }
    }
  }

  void _showBanner(String text) {
    _bannerTimer?.cancel();
    setState(() => _banner = text);
    _bannerTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _banner = null);
    });
  }

  void _tap(TasbeehController c) {
    final t = context.l10n;
    final event = c.tap();
    if (c.sound) SystemSound.play(SystemSoundType.click);
    switch (event) {
      case TasbeehEvent.tick:
        if (c.vibrate) HapticFeedback.selectionClick();
      case TasbeehEvent.milestone:
        if (c.vibrate) _buzz(2, strong: false);
        _pulse.forward(from: 0);
        _showBanner(t.reachedN(arNum(c.count)));
      case TasbeehEvent.round:
        if (c.vibrate) _buzz(2);
        _pulse.forward(from: 0);
        _showBanner(c.isSequence ? t.movedTo(c.text) : t.roundDone(arNum(c.rounds)));
      case TasbeehEvent.sequenceDone:
        if (c.vibrate) _buzz(3);
        _pulse.forward(from: 0);
        _showBanner(t.mayAllahAccept);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context).tasbeeh;
    final t = context.l10n;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(t.tasbeeh),
          actions: [
            IconButton(
              tooltip: c.vibrate ? t.vibrationOff : t.vibrationOn,
              icon: Icon(c.vibrate ? Icons.vibration : Icons.mobile_off_outlined),
              onPressed: () => c.setVibrate(!c.vibrate),
            ),
            IconButton(
              tooltip: c.sound ? t.soundOff : t.soundOn,
              icon: Icon(c.sound ? Icons.volume_up_outlined : Icons.volume_off_outlined),
              onPressed: () => c.setSound(!c.sound),
            ),
            IconButton(
              tooltip: t.reset,
              icon: const Icon(Icons.refresh),
              onPressed: c.count == 0 && c.rounds == 0 ? null : c.reset,
            ),
          ],
        ),
        body: Column(
          children: [
            _PhraseChips(controller: c),
            const SizedBox(height: 8),
            if (c.isSequence) _SequenceSteps(controller: c) else _TargetPicker(controller: c),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _tap(c),
                child: _Counter(controller: c, pulse: _pulse, banner: _banner),
              ),
            ),
            _Stats(controller: c),
          ],
        ),
      ),
    );
  }
}

class _PhraseChips extends StatelessWidget {
  const _PhraseChips({required this.controller});

  final TasbeehController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: TasbeehController.phrases.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) => ChoiceChip(
          avatar: i == 0 ? const Icon(Icons.mosque_outlined, size: 18) : null,
          label: Text(i == 0 ? context.l10n.afterPrayer : TasbeehController.phrases[i - 1]),
          selected: c.selection == i,
          onSelected: (_) => c.select(i),
        ),
      ),
    );
  }
}

class _TargetPicker extends StatelessWidget {
  const _TargetPicker({required this.controller});

  final TasbeehController controller;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<int>(
      showSelectedIcon: false,
      segments: [
        for (final t in TasbeehController.targets)
          ButtonSegment(value: t, label: Text(t == 0 ? context.l10n.openTarget : arNum(t))),
      ],
      selected: {controller.selectedTarget},
      onSelectionChanged: (s) => controller.setTarget(s.first),
    );
  }
}

class _SequenceSteps extends StatelessWidget {
  const _SequenceSteps({required this.controller});

  final TasbeehController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const steps = TasbeehController.afterPrayer;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < steps.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == controller.step ? 28 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: i <= controller.step ? AppColors.gold : AppColors.gold.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          context.l10n.stepOf(arNum(controller.step + 1), arNum(steps.length)),
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.controller, required this.pulse, required this.banner});

  final TasbeehController controller;
  final Animation<double> pulse;
  final String? banner;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  c.text,
                  key: ValueKey(c.text),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  style: (c.text.length > 40 ? theme.textTheme.titleMedium : theme.textTheme.headlineSmall)?.copyWith(
                    height: 1.8,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            AnimatedBuilder(
              animation: pulse,
              builder: (context, child) {
                final t = pulse.value;
                final scale = 1 + 0.08 * (t < 0.5 ? t * 2 : (1 - t) * 2);
                return Transform.scale(scale: pulse.isAnimating ? scale : 1, child: child);
              },
              child: SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(end: c.ratio),
                      duration: const Duration(milliseconds: 180),
                      builder: (_, value, _) => CircularProgressIndicator(
                        value: value,
                        strokeWidth: 12,
                        strokeCap: StrokeCap.round,
                        color: AppColors.gold,
                        backgroundColor: AppColors.gold.withValues(alpha: 0.15),
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          arNum(c.count),
                          style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          c.target == 0 ? context.l10n.openCount : context.l10n.ofN(arNum(c.target)),
                          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 40,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                transitionBuilder: (child, a) => FadeTransition(
                  opacity: a,
                  child: ScaleTransition(scale: Tween(begin: 0.8, end: 1.0).animate(a), child: child),
                ),
                child: banner == null
                    ? _Beads(rounds: c.rounds, key: const ValueKey('beads'))
                    : Container(
                        key: ValueKey(banner),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(banner!, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.tapAnywhere,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

/// One bead per completed round, up to ten, then a number.
class _Beads extends StatelessWidget {
  const _Beads({super.key, required this.rounds});

  final int rounds;

  @override
  Widget build(BuildContext context) {
    if (rounds == 0) return const SizedBox.shrink();
    final shown = rounds.clamp(0, 10);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < shown; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 14,
            height: 14,
            decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
          ),
        if (rounds > 10) ...[
          const SizedBox(width: 6),
          Text('+${arNum(rounds - 10)}', style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.controller});

  final TasbeehController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                _Stat(label: c.isSequence ? context.l10n.completions : context.l10n.rounds, value: c.rounds),
                _Stat(label: context.l10n.total, value: c.total),
                _Stat(label: context.l10n.today, value: c.today),
                Expanded(
                  child: TextButton.icon(
                    onPressed: c.canUndo ? c.undo : null,
                    icon: const Icon(Icons.undo),
                    label: Text(context.l10n.undo),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(arNum(value), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}
