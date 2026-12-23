import 'package:flutter/material.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/state/last_ten_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic.dart';
import '../../../core/utils/hijri_date.dart';
import '../../../core/utils/ramadan_night.dart';

const laylatAlQadrDua = 'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي';

/// The latest night that has begun.
HijriDate begunNightOf(AppScope scope) {
  final now = DateTime.now();
  return hijriNight(now, turnsAt: scope.prayer.maghrib(now), offset: scope.settings.hijriOffset);
}

class LastTenView extends StatefulWidget {
  const LastTenView({super.key});

  @override
  State<LastTenView> createState() => _LastTenViewState();
}

class _LastTenViewState extends State<LastTenView> {
  int? _selected;
  TextEditingController? _duas;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _duas ??= TextEditingController(text: AppScope.of(context).lastTen.duas);
  }

  @override
  void dispose() {
    _duas?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final t = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7);
    final hijri = HijriDate(scope.settings.hijriOffset);
    final begun = begunNightOf(scope);
    final year = hijri.year;
    // After the last sunset of Ramadan the night is already Shawwal's.
    final current = begun.isRamadan ? begun.day : hijri.day;
    final night = _selected ?? current.clamp(21, 30);

    return Scaffold(
      appBar: AppBar(title: Text(t.lastTenLog)),
      body: ListenableBuilder(
        listenable: scope.lastTen,
        builder: (context, _) {
          final deeds = scope.lastTen.deedsOf(year, night);
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Text(
                'تَحَرَّوْا لَيْلَةَ الْقَدْرِ فِي الْوِتْرِ مِنَ الْعَشْرِ الْأَوَاخِرِ مِنْ رَمَضَانَ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTheme.quran(context, size: 20).copyWith(height: 1.9),
              ),
              Text(t.lastTenHadithSource, textAlign: TextAlign.center, style: muted),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final n in LastTenController.nights)
                    _NightTile(
                      night: n,
                      count: scope.lastTen.deedsOf(year, n).length,
                      selected: n == night,
                      onTap: n > current ? null : () => setState(() => _selected = n),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(t.lastTenOddHint, textAlign: TextAlign.center, style: muted),
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Text(
                        t.nightOf(arNum(night)),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    for (final d in NightDeed.values)
                      CheckboxListTile(
                        value: deeds.contains(d),
                        onChanged: (_) => scope.lastTen.toggle(year, night, d),
                        title: Text(switch (d) {
                          NightDeed.qiyam => t.deedQiyam,
                          NightDeed.quran => t.deedQuran,
                          NightDeed.dua => t.deedDua,
                          NightDeed.istighfar => t.deedIstighfar,
                          NightDeed.sadaqah => t.deedSadaqah,
                        }),
                      ),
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
                      Text(
                        laylatAlQadrDua,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTheme.quran(context, size: 20).copyWith(height: 1.8),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _duas,
                        minLines: 3,
                        maxLines: null,
                        maxLength: 2000,
                        onChanged: scope.lastTen.setDuas,
                        decoration: InputDecoration(
                          labelText: t.myDuas,
                          hintText: t.myDuasHint,
                          alignLabelWithHint: true,
                          counterText: '',
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(t.lastTenPrivate, textAlign: TextAlign.center, style: muted),
            ],
          );
        },
      ),
    );
  }
}

class _NightTile extends StatelessWidget {
  const _NightTile({required this.night, required this.count, required this.selected, required this.onTap});

  final int night;
  final int count;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final odd = night.isOdd;
    final ink = selected ? Colors.white : scheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: '${context.l10n.nightOf(arNum(night))}، ${arNum(count)}/${arNum(NightDeed.values.length)}',
      excludeSemantics: true,
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: Material(
          color: selected ? AppColors.primary : AppColors.gold.withValues(alpha: count > 0 ? 0.25 : 0.06),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: AppColors.gold.withValues(alpha: odd ? 1 : 0.35),
              width: odd ? 2 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      arNum(night),
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: ink),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < NightDeed.values.length; i++)
                          Container(
                            width: 5,
                            height: 5,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i < count ? AppColors.gold : ink.withValues(alpha: 0.2),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
