import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/dua_notebook_controller.dart';
import '../../../core/state/prayer_controller.dart';
import '../../../core/state/prayer_stage.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/utils/hijri_date.dart';
import '../../../core/utils/ramadan_night.dart';
import '../../adhkar/data/adhkar_data.dart';
import '../../adhkar/view/dhikr_list_view.dart';
import '../../duas/view/dua_notebook_view.dart';
import '../../duas/view/share_dua_view.dart';
import '../../khatma/view/listen_wird_button.dart';
import '../../khatma/view/plan_adjustment_card.dart';
import '../../mushaf/view/surah_list_view.dart';
import '../../ramadan/view/last_ten_view.dart';
import '../../ramadan/view/taraweeh_view.dart';
import '../../reminders/view/reminders_view.dart';
import 'location_update.dart';
import 'ramadan_countdown_card.dart';
import 'settings_sheet.dart';
import '../../adhkar/data/adhkar_l10n.dart';

class TodayView extends StatelessWidget {
  const TodayView({super.key, required this.onOpenKhatma});

  final VoidCallback onOpenKhatma;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([scope.settings, scope.prayer, scope.khatma, scope.reminders, scope.taraweeh]),
      builder: (context, _) {
        final hijri = HijriDate(scope.settings.hijriOffset);
        final now = DateTime.now();
        final tonight = hijriNight(now, turnsAt: scope.prayer.fajr(now), offset: scope.settings.hijriOffset);
        final moment = duaMomentAt(
          now,
          fajr: scope.prayer.fajr(now),
          maghrib: scope.prayer.maghrib(now),
          fasting: hijri.isRamadan,
        );
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _Header(hijri: hijri),
              const SizedBox(height: 16),
              const _CountdownCard(),
              if (moment != null) ...[const SizedBox(height: 12), DuaMomentCard(moment: moment)],
              if (!hijri.isRamadan) ...[
                const SizedBox(height: 12),
                _RamadanCountdown(hijri: hijri, tonightIsRamadan: begunNightOf(scope).isRamadan),
              ],
              if (!scope.prayer.hasLocation) ...[const SizedBox(height: 12), const _LocationPrompt()],
              if (hijri.isLastTen || begunNightOf(scope).isLastTen) ...[
                const SizedBox(height: 12),
                const _LastTenBanner(),
              ],
              const SizedBox(height: 12),
              _WirdCard(onOpenKhatma: onOpenKhatma),
              PlanAdjustmentCard(khatma: scope.khatma, padding: const EdgeInsets.only(top: 12)),
              if (tonight.isRamadan) ...[const SizedBox(height: 12), _TaraweehCard(tonight: tonight)],
              const SizedBox(height: 12),
              const _AdhkarShortcut(),
              const SizedBox(height: 12),
              if (!scope.reminders.enabled) ...[
                Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    leading: const Icon(Icons.notifications_active_outlined, color: AppColors.gold, size: 30),
                    title: Text(context.l10n.enableReminders, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(context.l10n.enableRemindersHint),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => openReminders(context),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _DuaCard(seed: hijri.isRamadan ? hijri.day : DateTime.now().day + DateTime.now().month * 31),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.hijri});

  final HijriDate hijri;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                hijri.isRamadan ? context.l10n.greetingRamadan : context.l10n.greeting,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(hijri.label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: context.l10n.settings,
          onPressed: () => showSettingsSheet(context),
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }
}

class _CountdownCard extends StatefulWidget {
  const _CountdownCard();

  @override
  State<_CountdownCard> createState() => _CountdownCardState();
}

class _CountdownCardState extends State<_CountdownCard> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final now = DateTime.now();
    final times = scope.prayer.timesFor(now);
    final stage = prayerStages(
      now: now,
      prayer: scope.prayer,
      reminders: scope.reminders,
      hijriOffset: scope.settings.hijriOffset,
    ).first;
    final target = stage.target;
    // With a time of its own the Friday prayer stands above, and dhuhr stays in the row.
    final mosqueFriday = mosqueFridayTime(now, scope.prayer, scope.reminders) != null;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.primaryLight, AppColors.primary],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
      child: Column(
        children: [
          const _PlaceChip(),
          const SizedBox(height: 12),
          if (target != null) ...[
            Text(
              stage.label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                formatCountdown(target.difference(now)),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.w800,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ] else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Text(
                stage.label,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800),
              ),
            ),
          const SizedBox(height: 4),
          Text(
            stage.caption,
            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              for (final p in times)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: p.prayer == stage.prayer && p.time == stage.adhan
                          ? Colors.white.withValues(alpha: 0.14)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isFridayPrayer(p.prayer, now) && !mosqueFriday ? context.l10n.prayerJumuah : p.name,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          child: Text(
                            formatTime(p.time).split(' ').first,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The place the times are for; a tap updates it, after a journey for example.
class _PlaceChip extends StatelessWidget {
  const _PlaceChip();

  @override
  Widget build(BuildContext context) {
    final prayer = AppScope.of(context).prayer;
    // Listens by itself: as a const child it is not rebuilt with its parent.
    return ListenableBuilder(listenable: prayer, builder: (context, _) => _build(context, prayer));
  }

  Widget _build(BuildContext context, PrayerController prayer) {
    final place = prayer.placeName;
    final locating = prayer.locating;
    return Semantics(
      button: true,
      label: locating ? context.l10n.locating : context.l10n.placeUpdate(place),
      excludeSemantics: true,
      child: Material(
        color: Colors.white.withValues(alpha: 0.12),
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: locating ? null : () => updateLocation(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (locating)
                    const LocatingSpinner(size: 16)
                  else
                    const Icon(Icons.location_on, size: 18, color: AppColors.gold),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      locating ? context.l10n.locating : place,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RamadanCountdown extends StatelessWidget {
  const _RamadanCountdown({required this.hijri, required this.tonightIsRamadan});

  final HijriDate hijri;
  final bool tonightIsRamadan;

  @override
  Widget build(BuildContext context) {
    final offset = AppScope.of(context).settings.hijriOffset;
    final start = dateOnly(HijriDate.nextRamadanStart(offset));
    final now = DateTime.now();
    // Counted in UTC so that a clock change does not lose a day.
    final days = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return RamadanCountdownCard(
      days: tonightIsRamadan ? 0 : days,
      start: start,
      year: HijriDate.forDate(start, offset).year,
      hijriDay: hijri.day,
    );
  }
}

class _LocationPrompt extends StatelessWidget {
  const _LocationPrompt();

  @override
  Widget build(BuildContext context) {
    final prayer = AppScope.of(context).prayer;
    // Listens by itself: as a const child it is not rebuilt with its parent.
    return ListenableBuilder(listenable: prayer, builder: (context, _) => _build(context, prayer));
  }

  Widget _build(BuildContext context, PrayerController prayer) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.location_on_outlined, color: AppColors.gold),
        title: Text(context.l10n.locationMeccaTitle),
        subtitle: Text(prayer.locating ? context.l10n.locating : context.l10n.locationMeccaHint),
        trailing: prayer.locating ? const LocatingSpinner(size: 22) : const Icon(Icons.chevron_right),
        onTap: prayer.locating ? null : () => updateLocation(context),
      ),
    );
  }
}

class _LastTenBanner extends StatelessWidget {
  const _LastTenBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold),
      ),
      child: Column(
        children: [
          Text(
            context.l10n.lastTenTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            laylatAlQadrDua,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTheme.quran(context, size: 20).copyWith(height: 1.8),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LastTenView())),
            icon: const Icon(Icons.checklist),
            label: Text(context.l10n.lastTenLog),
          ),
        ],
      ),
    );
  }
}

class _WirdCard extends StatelessWidget {
  const _WirdCard({required this.onOpenKhatma});

  final VoidCallback onOpenKhatma;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scope = AppScope.of(context);
    final khatma = scope.khatma;

    if (!khatma.isActive) {
      return Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: const Icon(Icons.track_changes, color: AppColors.gold, size: 32),
          title: Text(context.l10n.planKhatma, style: const TextStyle(fontWeight: FontWeight.w700)),
          subtitle: Text(context.l10n.planKhatmaHint),
          trailing: const Icon(Icons.chevron_right),
          onTap: onOpenKhatma,
        ),
      );
    }

    final active = !khatma.notStartedYet && !khatma.isFinished;
    final page = active ? khatma.nextPage : scope.settings.lastPage;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.menu_book, color: AppColors.gold),
                const SizedBox(width: 8),
                Text(
                  context.l10n.todaysWird,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                if (active)
                  Text(
                    context.l10n.percent(arNum((khatma.todayRatio * 100).floor())),
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              khatma.isFinished
                  ? context.l10n.planFinished
                  : khatma.notStartedYet
                  ? context.l10n.planStartsIn(-khatma.dayIndex, arNum(-khatma.dayIndex))
                  : khatma.wirdPages(context.l10n, context.l10n.pageRange),
            ),
            if (active) ...[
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
            ],
            const SizedBox(height: 14),
            FilledButton(onPressed: () => openMushaf(context, page), child: Text(context.l10n.continueReading)),
            if (active) ListenWirdButton(khatma: khatma),
          ],
        ),
      ),
    );
  }
}

class _TaraweehCard extends StatelessWidget {
  const _TaraweehCard({required this.tonight});

  final HijriDate tonight;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final portion = AppScope.of(context).taraweeh.portion(tonight.year, tonight.day);
    final juz = portion.juz;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: const Icon(Icons.mosque_outlined, color: AppColors.gold, size: 30),
        title: Text(t.taraweehCard, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(juz != null ? t.juzN(arNum(juz)) : t.pageRange(arNum(portion.from), arNum(portion.to))),
        trailing: Icon(portion.done ? Icons.check_circle : Icons.chevron_right),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => TaraweehView(year: tonight.year, night: tonight.day),
          ),
        ),
      ),
    );
  }
}

class _AdhkarShortcut extends StatelessWidget {
  const _AdhkarShortcut();

  @override
  Widget build(BuildContext context) {
    final prayer = AppScope.of(context).prayer;
    final now = DateTime.now();
    final times = prayer.today();
    final asr = times[3].time;
    final isMorning = now.isBefore(asr) && now.isAfter(times[0].time);
    final category = adhkarCategories.firstWhere((c) => c.id == (isMorning ? 'morning' : 'evening'));

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(category.icon, color: AppColors.gold, size: 30),
        title: Text(context.l10n.adhkarForNow),
        subtitle: Text(category.localizedTitle(context.l10n), style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => DhikrListView(category: category))),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard({required this.seed});

  final int seed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dua = duaOfDay(seed);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.volunteer_activism, color: AppColors.gold),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.duaOfTheDay,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                ShareDuaButton(text: dua.text, source: dua.localizedSource),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              dua.text,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: AppTheme.quran(context, size: 20).copyWith(height: 1.9),
            ),
            const SizedBox(height: 8),
            Text(
              dua.localizedSource,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
