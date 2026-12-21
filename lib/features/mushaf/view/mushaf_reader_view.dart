import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic.dart';

class MushafReaderView extends StatefulWidget {
  const MushafReaderView({super.key, required this.initialPage});

  final int initialPage;

  @override
  State<MushafReaderView> createState() => _MushafReaderViewState();
}

class _MushafReaderViewState extends State<MushafReaderView> {
  late final PageController _controller = PageController(initialPage: widget.initialPage - 1);
  late int _page = widget.initialPage;
  bool _chrome = true;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPage(_page));
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller.dispose();
    super.dispose();
  }

  void _onPage(int page) {
    setState(() => _page = page);
    final scope = AppScope.of(context);
    scope.settings.setLastPage(page);
    scope.khatma.onPageRead(page);
  }

  void _toggleChrome() {
    setState(() => _chrome = !_chrome);
    SystemChrome.setEnabledSystemUIMode(
      _chrome ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final settings = scope.settings;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final bookmarked = settings.bookmarks.contains(_page);
        return Scaffold(
          backgroundColor: theme.brightness == Brightness.dark ? AppColors.night : AppColors.paper,
          body: Stack(
            children: [
              GestureDetector(
                onTap: _toggleChrome,
                child: PageView.builder(
                  controller: _controller,
                  itemCount: QuranRepository.totalPages,
                  onPageChanged: (i) => _onPage(i + 1),
                  itemBuilder: (context, i) => _MushafPage(page: i + 1, fontSize: settings.fontSize),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                top: _chrome ? 0 : -120,
                left: 0,
                right: 0,
                child: _TopBar(
                  page: _page,
                  bookmarked: bookmarked,
                  onBookmark: () => settings.toggleBookmark(_page),
                  onSettings: () => _showReaderSettings(context),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 200),
                bottom: _chrome ? 0 : -100,
                left: 0,
                right: 0,
                child: _BottomBar(page: _page),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showReaderSettings(BuildContext context) {
    final settings = AppScope.of(context).settings;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: settings,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('حجم الخط', style: Theme.of(context).textTheme.titleMedium),
              Row(
                children: [
                  const Icon(Icons.text_decrease),
                  Expanded(
                    child: Slider(
                      value: settings.fontSize,
                      min: 18,
                      max: 40,
                      divisions: 11,
                      activeColor: AppColors.gold,
                      onChanged: settings.setFontSize,
                    ),
                  ),
                  const Icon(Icons.text_increase),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('الوضع الليلي'),
                subtitle: const Text('مريح للقراءة في التراويح والليل'),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (v) => settings.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MushafPage extends StatelessWidget {
  const _MushafPage({required this.page, required this.fontSize});

  final int page;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final segments = QuranRepository.segments(page);
    final base = AppTheme.quran(context, size: fontSize);
    final short = page <= 2;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 72, 20, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in segments) ...[
              if (s.startsSurah) _SurahHeader(surah: s.surah),
              if (s.startsSurah && QuranRepository.showBasmala(s.surah))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(QuranRepository.basmala, textAlign: TextAlign.center, style: base),
                ),
              Text.rich(
                TextSpan(
                  children: [
                    for (var v = s.start; v <= s.end; v++) ...[
                      TextSpan(text: '${QuranRepository.verse(s.surah, v)} '),
                      TextSpan(
                        text: '${QuranRepository.verseEnd(v)} ',
                        style: base.copyWith(color: AppColors.gold),
                      ),
                    ],
                  ],
                ),
                textAlign: short ? TextAlign.center : TextAlign.justify,
                style: base,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final int surah;

  @override
  Widget build(BuildContext context) {
    final info = QuranRepository.surahs[surah - 1];
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold, width: 1.2),
        color: AppColors.gold.withValues(alpha: 0.08),
      ),
      child: Row(
        children: [
          Text(info.isMakki ? 'مكية' : 'مدنية', style: Theme.of(context).textTheme.bodySmall),
          Expanded(
            child: Text(
              'سورة ${info.name}',
              textAlign: TextAlign.center,
              style: AppTheme.quran(context, size: 22).copyWith(height: 1.4),
            ),
          ),
          Text('${arNum(info.versesCount)} آية', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.page,
    required this.bookmarked,
    required this.onBookmark,
    required this.onSettings,
  });

  final int page;
  final bool bookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.scaffoldBackgroundColor.withValues(alpha: 0.96),
      elevation: 1,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const BackButton(),
              Expanded(
                child: Text(
                  'سورة ${QuranRepository.pageTitle(page)}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: 'علامة',
                onPressed: onBookmark,
                icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border, color: AppColors.gold),
              ),
              IconButton(
                tooltip: 'إعدادات القراءة',
                onPressed: onSettings,
                icon: const Icon(Icons.text_fields),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final khatma = AppScope.of(context).khatma;
    return Material(
      color: theme.scaffoldBackgroundColor.withValues(alpha: 0.96),
      elevation: 1,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: ListenableBuilder(
            listenable: khatma,
            builder: (context, _) => Row(
              children: [
                Text('الجزء ${arNum(QuranRepository.juzOfPage(page))}'),
                const Spacer(),
                if (khatma.isActive && !khatma.notStartedYet)
                  Text(
                    'ورد اليوم ${arNum(khatma.todayDone)}/${arNum(khatma.todayTarget)}',
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                const Spacer(),
                Text('صفحة ${arNum(page)}'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
