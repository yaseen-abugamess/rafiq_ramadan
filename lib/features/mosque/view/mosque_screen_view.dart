import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/prayer_controller.dart';
import '../../../core/state/prayer_stage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/utils/hijri_date.dart';

/// A display for the wall of a mosque: read from far away and left on all day.
class MosqueScreenView extends StatefulWidget {
  const MosqueScreenView({super.key});

  @override
  State<MosqueScreenView> createState() => _MosqueScreenViewState();
}

class _MosqueScreenViewState extends State<MosqueScreenView> {
  late final Timer _timer;
  Timer? _hideClose;
  bool _showClose = true;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    WakelockPlus.enable().catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _hideCloseLater();
  }

  @override
  void dispose() {
    _timer.cancel();
    _hideClose?.cancel();
    WakelockPlus.disable().catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _hideCloseLater() {
    _hideClose?.cancel();
    _hideClose = Timer(const Duration(seconds: 5), () => setState(() => _showClose = false));
  }

  void _touch() {
    setState(() => _showClose = true);
    _hideCloseLater();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final now = DateTime.now();
    final stage = prayerStages(
      now: now,
      prayer: scope.prayer,
      reminders: scope.reminders,
      hijriOffset: scope.settings.hijriOffset,
      prayersOnly: true,
    ).first;
    // The day the stage belongs to: tomorrow once isha is over.
    final day = [for (var d = -1; d < 2; d++) DateTime(now.year, now.month, now.day + d)].firstWhere(
      (day) => scope.prayer.timesFor(day).any((p) => p.prayer == stage.prayer && p.time == stage.adhan),
      orElse: () => now,
    );
    // Moves by a few points each minute, so that nothing burns into the panel.
    final shift = Offset((now.minute % 5 - 2) * 2, (now.minute ~/ 5 % 5 - 2) * 2);

    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.night,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _touch,
          child: Stack(
            children: [
              SafeArea(
                minimum: const EdgeInsets.all(12),
                child: Transform.translate(
                  offset: shift,
                  // Sizes follow the screen, not the text size chosen on the phone.
                  child: MediaQuery.withNoTextScaling(
                    child: LayoutBuilder(
                      builder: (context, box) => box.maxWidth > box.maxHeight
                          ? _landscape(context, stage, day, now)
                          : _portrait(context, stage, day, now),
                    ),
                  ),
                ),
              ),
              if (_showClose)
                SafeArea(
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: IconButton.filled(
                        tooltip: context.l10n.mosqueScreenClose,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _landscape(BuildContext context, PrayerStage stage, DateTime day, DateTime now) => Column(
    children: [
      Expanded(flex: 2, child: _Heading(now: now)),
      Expanded(
        flex: 5,
        child: Row(
          children: [
            Expanded(child: _Clock(now: now)),
            const SizedBox(width: 24),
            Expanded(
              child: _Stage(stage: stage, now: now),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Expanded(
        flex: 4,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in _rows(context, day, stage))
              Expanded(
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: _PrayerBox(row, wide: false)),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _portrait(BuildContext context, PrayerStage stage, DateTime day, DateTime now) => Column(
    children: [
      Expanded(flex: 3, child: _Heading(now: now)),
      Expanded(flex: 4, child: _Clock(now: now)),
      Expanded(
        flex: 5,
        child: _Stage(stage: stage, now: now),
      ),
      const SizedBox(height: 12),
      for (final row in _rows(context, day, stage))
        Expanded(
          flex: 2,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: _PrayerBox(row, wide: true)),
        ),
    ],
  );

  List<_Row> _rows(BuildContext context, DateTime day, PrayerStage stage) {
    final scope = AppScope.of(context);
    var index = 0;
    return [
      for (final p in scope.prayer.timesFor(day))
        if (p.prayer == Prayer.sunrise)
          _Row(name: p.name, adhan: p.time, sunrise: true)
        else if (isFridayPrayer(p.prayer, day))
          _Row(
            name: context.l10n.prayerJumuah,
            adhan: mosqueFridayTime(day, scope.prayer, scope.reminders) ?? p.time,
            // The place of dhuhr among the iqama times is still taken.
            iqama: index++ < 0 ? p.time : null,
            current: p.prayer == stage.prayer,
          )
        else
          _Row(
            name: p.name,
            adhan: p.time,
            iqama: p.time.add(Duration(minutes: scope.reminders.iqamaDelay(index++))),
            current: p.prayer == stage.prayer,
          ),
    ];
  }
}

class _Row {
  const _Row({required this.name, required this.adhan, this.iqama, this.current = false, this.sunrise = false});

  final String name;
  final DateTime adhan;
  final DateTime? iqama;
  final bool current;

  /// The end of fajr, with no adhan of its own.
  final bool sunrise;
}

/// Text as large as its place allows.
class _Fit extends StatelessWidget {
  const _Fit(this.text, {this.color = Colors.white, this.weight = FontWeight.w700, this.ltr = false});

  final String text;
  final Color color;
  final FontWeight weight;
  final bool ltr;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Text(
      text,
      textDirection: ltr ? TextDirection.ltr : null,
      style: TextStyle(
        color: color,
        fontSize: 40,
        height: 1.35,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

String _time(DateTime t) => formatTime(t).replaceAll('\u200E', '').split(' ').first;

class _Heading extends StatelessWidget {
  const _Heading({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final name = scope.reminders.mosqueName;
    final friday = scope.reminders.fridayTime;
    final language = Localizations.localeOf(context).languageCode;
    final date = [
      DateFormat.EEEE(language).format(now),
      HijriDate(scope.settings.hijriOffset).label,
      '${arNum(now.day)}/${arNum(now.month)}/${arNum(now.year)}',
      if (friday != null && now.weekday != DateTime.friday)
        context.l10n.mosqueFridayAt(formatTime(DateTime(now.year, now.month, now.day, friday.hour, friday.minute))),
    ].join('  •  ');
    return Column(
      children: [
        Expanded(
          flex: 3,
          child: _Fit(name.isEmpty ? scope.prayer.placeName : name, color: AppColors.gold, weight: FontWeight.w800),
        ),
        Expanded(
          flex: 2,
          child: _Fit(date, color: AppColors.nightInk, weight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) => SizedBox.expand(child: _Fit(_time(now), weight: FontWeight.w800, ltr: true));
}

class _Stage extends StatelessWidget {
  const _Stage({required this.stage, required this.now});

  final PrayerStage stage;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final target = stage.target;
    return Column(
      children: [
        Expanded(
          flex: 2,
          child: _Fit(stage.label, color: AppColors.nightInk, weight: FontWeight.w600),
        ),
        if (target != null)
          Expanded(
            flex: 4,
            child: _Fit(
              formatCountdown(target.difference(now)),
              color: stage.kind == StageKind.iqama ? AppColors.gold : Colors.white,
              weight: FontWeight.w800,
              ltr: true,
            ),
          ),
        if (stage.kind != StageKind.adhan)
          Expanded(flex: 2, child: _Fit(context.l10n.mosqueSilence, color: AppColors.gold)),
      ],
    );
  }
}

class _PrayerBox extends StatelessWidget {
  const _PrayerBox(this.row, {required this.wide});

  final _Row row;

  /// Name and times side by side, for a tall screen.
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final iqama = row.iqama;
    final name = _Fit(row.name, color: row.current ? AppColors.gold : AppColors.nightInk);
    Widget time(String label, DateTime value) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (label.isNotEmpty)
          Flexible(
            child: _Fit('$label ', color: AppColors.nightMuted, weight: FontWeight.w500),
          ),
        Flexible(child: _Fit(_time(value), ltr: true)),
      ],
    );
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: row.current ? AppColors.primaryLight : AppColors.nightSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: row.current ? AppColors.gold : Colors.transparent, width: 2),
        ),
        child: wide
            ? Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Align(alignment: AlignmentDirectional.centerStart, child: name),
                  ),
                  Expanded(flex: 4, child: time(row.sunrise ? '' : t.mosqueAdhan, row.adhan)),
                  const SizedBox(width: 8),
                  Expanded(flex: 4, child: iqama == null ? const SizedBox() : time(t.mosqueIqama, iqama)),
                ],
              )
            : Column(
                children: [
                  Expanded(flex: 3, child: name),
                  Expanded(flex: 4, child: _Fit(_time(row.adhan), weight: FontWeight.w800, ltr: true)),
                  Expanded(flex: 2, child: iqama == null ? const SizedBox() : time(t.mosqueIqama, iqama)),
                ],
              ),
      ),
    );
  }
}
