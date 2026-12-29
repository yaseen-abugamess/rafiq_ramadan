import 'package:flutter/material.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/data/quran_meanings.dart';
import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/taraweeh_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../mushaf/view/surah_list_view.dart';

class TaraweehView extends StatefulWidget {
  const TaraweehView({super.key, required this.year, required this.night});

  final int year;
  final int night;

  @override
  State<TaraweehView> createState() => _TaraweehViewState();
}

class _TaraweehViewState extends State<TaraweehView> {
  Future<Map<int, SurahMeanings>>? _meanings;
  Set<int> _surahs = {};

  MeaningEdition get _edition => MeaningEdition.of(AppLang.locale.languageCode);

  void _load(TaraweehController controller, Set<int> surahs, {bool retry = false}) {
    if (!retry && _meanings != null && _surahs.containsAll(surahs) && surahs.containsAll(_surahs)) return;
    _surahs = surahs;
    _meanings = controller.meanings.load(_edition, surahs);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).taraweeh;
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.taraweehTitle)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final portion = controller.portion(widget.year, widget.night);
          final segments = [
            for (var p = portion.from; p <= portion.to; p++)
              for (final s in QuranRepository.segments(p)) (p, s),
          ];
          _load(controller, {for (final (_, s) in segments) s.surah});
          return FutureBuilder(
            future: _meanings,
            builder: (context, snapshot) {
              final ready = snapshot.connectionState == ConnectionState.done;
              final data = ready ? snapshot.data : null;
              final rows = <Widget Function(BuildContext)>[
                (_) => _PortionCard(controller: controller, year: widget.year, night: widget.night, portion: portion),
                (_) => _MeaningsHeader(edition: _edition, version: data?.values.firstOrNull?.version),
                if (!ready)
                  (_) => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (data == null)
                  (_) => _LoadError(onRetry: () => setState(() => _load(controller, _surahs, retry: true)))
                else
                  for (final (page, s) in segments) ..._segmentRows(page, s, data[s.surah]),
              ];
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32).safeBottom(context),
                itemCount: rows.length,
                itemBuilder: (context, i) => rows[i](context),
              );
            },
          );
        },
      ),
    );
  }

  Iterable<Widget Function(BuildContext)> _segmentRows(int page, PageSegment s, SurahMeanings? meanings) {
    final verses = [
      for (var v = s.start; v <= s.end; v++)
        if (meanings?.verses[v] case final m? when m.text.trim().isNotEmpty) (v, m),
    ];
    // The Arabic edition explains only the words that need it.
    if (verses.isEmpty) return const [];
    return [
      (context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 4),
        child: Text(
          '${QuranRepository.surahName(s.surah)} · ${context.l10n.pageN(arNum(page))}',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: AppColors.gold),
        ),
      ),
      for (final (v, m) in verses) (_) => _VerseMeaningTile(verse: v, meaning: m),
    ];
  }
}

class _PortionCard extends StatelessWidget {
  const _PortionCard({required this.controller, required this.year, required this.night, required this.portion});

  final TaraweehController controller;
  final int year;
  final int night;
  final TaraweehPortion portion;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.nightOf(arNum(night)), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(t.taraweehChoose),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              key: ValueKey(portion.juz),
              initialValue: portion.juz,
              isExpanded: true,
              hint: Text(t.taraweehCustom),
              items: [for (var j = 1; j <= 30; j++) DropdownMenuItem(value: j, child: Text(t.juzN(arNum(j))))],
              onChanged: (j) => j == null ? null : controller.setJuz(year, night, j),
            ),
            const SizedBox(height: 8),
            _PageStepper(label: t.fromPage, page: portion.from, onChanged: (p) => controller.setFrom(year, night, p)),
            _PageStepper(label: t.toPage, page: portion.to, onChanged: (p) => controller.setTo(year, night, p)),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => openMushaf(context, portion.from),
              icon: const Icon(Icons.menu_book),
              label: Text(t.taraweehOpen),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: portion.done,
              onChanged: (v) => controller.setDone(year, night, v ?? false),
              title: Text(t.taraweehDone),
              subtitle: Text(t.taraweehDoneHint),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageStepper extends StatelessWidget {
  const _PageStepper({required this.label, required this.page, required this.onChanged});

  final String label;
  final int page;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(
                '${arNum(page)} · ${QuranRepository.pageTitle(page)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: '$label: ${t.previousPage}',
          onPressed: page > 1 ? () => onChanged(page - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        IconButton(
          tooltip: '$label: ${t.nextPage}',
          onPressed: page < QuranRepository.totalPages ? () => onChanged(page + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}

class _MeaningsHeader extends StatelessWidget {
  const _MeaningsHeader({required this.edition, required this.version});

  final MeaningEdition edition;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.7);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLang.isArabic ? t.meaningsWords : t.meaningsVerses,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(t.meaningsBefore, style: muted),
          Text('${edition.title} · QuranEnc.com · V${version ?? edition.version}', style: muted),
        ],
      ),
    );
  }
}

class _VerseMeaningTile extends StatelessWidget {
  const _VerseMeaningTile({required this.verse, required this.meaning});

  final int verse;
  final VerseMeaning meaning;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Text(
              arNum(verse),
              style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.gold),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meaning.text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.8)),
                if (meaning.footnotes.trim().isNotEmpty)
                  Text(
                    meaning.footnotes,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, height: 1.6),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(context.l10n.meaningsOffline, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: onRetry, child: Text(context.l10n.retry)),
        ],
      ),
    );
  }
}
