import 'package:flutter/material.dart';

import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../downloads/view/downloads_view.dart';
import 'mushaf_reader_view.dart';

void openMushaf(BuildContext context, int page) {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => MushafReaderView(initialPage: page)),
  );
}

class SurahListView extends StatefulWidget {
  const SurahListView({super.key});

  @override
  State<SurahListView> createState() => _SurahListViewState();
}

class _SurahListViewState extends State<SurahListView> {
  String _query = '';

  String _normalize(String s) => s
      .replaceAll(RegExp('[ً-ْٰ]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ة', 'ه')
      .toLowerCase()
      .replaceAll(RegExp(r"[\s'\-]"), '');

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    final t = context.l10n;
    final q = _normalize(_query.trim());
    final surahs = q.isEmpty
        ? QuranRepository.surahs
        : QuranRepository.surahs
              .where(
                (s) =>
                    _normalize(s.name).contains(q) ||
                    _normalize(QuranRepository.surahNameArabic(s.number)).contains(q) ||
                    '${s.number}' == q,
              )
              .toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(t.tabMushaf),
          actions: [
            IconButton(
              tooltip: t.downloadedRecitations,
              onPressed: () => openDownloads(context),
              icon: const Icon(Icons.download_for_offline_outlined),
            ),
          ],
          bottom: TabBar(
            indicatorColor: AppColors.gold,
            tabs: [
              Tab(text: t.tabSurahs),
              Tab(text: t.tabJuz),
              Tab(text: t.tabBookmarks),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: settings,
          builder: (context, _) => TabBarView(
            children: [
              CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Column(
                        children: [
                          _ContinueCard(page: settings.lastPage),
                          const SizedBox(height: 12),
                          TextField(
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: t.searchSurah,
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Theme.of(context).colorScheme.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverList.separated(
                    itemCount: surahs.length,
                    separatorBuilder: (_, _) => const Divider(indent: 72),
                    itemBuilder: (context, i) => _SurahTile(surah: surahs[i]),
                  ),
                ],
              ),
              ListView.separated(
                itemCount: QuranRepository.juzStartPages.length,
                separatorBuilder: (_, _) => const Divider(indent: 72),
                itemBuilder: (context, i) {
                  final page = QuranRepository.juzStartPages[i];
                  return ListTile(
                    leading: _NumberBadge(i + 1),
                    title: Text(t.juzN(arNum(i + 1))),
                    subtitle: Text('${QuranRepository.pageTitle(page)} • ${t.pageN(arNum(page))}'),
                    onTap: () => openMushaf(context, page),
                  );
                },
              ),
              _BookmarksTab(pages: settings.bookmarks.toList()..sort()),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openMushaf(context, page),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.auto_stories, color: AppColors.gold, size: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.l10n.continueWhereLeft, style: const TextStyle(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(
                      '${context.l10n.surahName(QuranRepository.pageTitle(page))} • ${context.l10n.pageN(arNum(page))}',
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final t = context.l10n;
    return ListTile(
      leading: _NumberBadge(surah.number),
      title: Text(t.surahName(surah.name), style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text('${surah.isMakki ? t.makki : t.madani} • ${t.versesCount(arNum(surah.versesCount))}'),
      trailing: Text(
        t.pageShort(arNum(surah.startPage)),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      onTap: () => openMushaf(context, surah.startPage),
    );
  }
}

class _NumberBadge extends StatelessWidget {
  const _NumberBadge(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Text(arNum(number), style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _BookmarksTab extends StatelessWidget {
  const _BookmarksTab({required this.pages});

  final List<int> pages;

  @override
  Widget build(BuildContext context) {
    if (pages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(context.l10n.noBookmarks, textAlign: TextAlign.center),
        ),
      );
    }
    return ListView.separated(
      itemCount: pages.length,
      separatorBuilder: (_, _) => const Divider(indent: 72),
      itemBuilder: (context, i) => ListTile(
        leading: const Icon(Icons.bookmark, color: AppColors.gold),
        title: Text(context.l10n.surahName(QuranRepository.pageTitle(pages[i]))),
        subtitle: Text(
          '${context.l10n.pageN(arNum(pages[i]))} • ${context.l10n.juzN(arNum(QuranRepository.juzOfPage(pages[i])))}',
        ),
        onTap: () => openMushaf(context, pages[i]),
      ),
    );
  }
}
