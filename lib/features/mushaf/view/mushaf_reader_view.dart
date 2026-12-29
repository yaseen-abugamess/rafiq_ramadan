import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/utils/safe_bottom.dart';
import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/recitation_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/arabic.dart';
import '../../downloads/view/downloads_view.dart';
import 'recitation_widgets.dart';

class MushafReaderView extends StatefulWidget {
  const MushafReaderView({super.key, required this.initialPage});

  final int initialPage;

  @override
  State<MushafReaderView> createState() => _MushafReaderViewState();
}

class _MushafReaderViewState extends State<MushafReaderView> {
  late final PageController _controller = PageController(initialPage: widget.initialPage - 1);
  late final RecitationController _recitation;
  late int _page = widget.initialPage;
  bool _chrome = true;
  AyahRef? _followed;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable().catchError((_) {});
    _recitation = AppScope.read(context).recitation;
    _followed = _recitation.current;
    _recitation.addListener(_onRecitation);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onPage(_page));
  }

  @override
  void dispose() {
    _recitation.removeListener(_onRecitation);
    WakelockPlus.disable().catchError((_) {});
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _controller.dispose();
    super.dispose();
  }

  void _onRecitation() {
    if (!mounted) return;
    final error = _recitation.error;
    if (error != null) {
      _recitation.clearError();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
    final current = _recitation.current;
    if (current == null || current == _followed) return;
    _followed = current;
    final page = current.page;
    if (page != _page && _controller.hasClients) {
      _controller.animateToPage(
        page - 1,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPage(int page) {
    if (!mounted) return;
    setState(() => _page = page);
    final scope = AppScope.read(context);
    scope.settings.setLastPage(page);
    // While the wird is being played, its pages count when they are heard, not when they turn.
    if (_recitation.wird == null) scope.khatma.onPageRead(page);
  }

  void _toggleChrome() {
    setState(() => _chrome = !_chrome);
    SystemChrome.setEnabledSystemUIMode(
      _chrome ? SystemUiMode.edgeToEdge : SystemUiMode.immersiveSticky,
    );
  }

  void _playPage() {
    final first = QuranRepository.segments(_page).first;
    _recitation.playFrom(first.surah, first.start);
  }

  void _onVerseTap(AyahRef ayah) {
    final settings = AppScope.read(context).settings;
    final text = QuranRepository.verse(ayah.surah, ayah.verse);
    final t = context.l10n;
    final title = t.verseTitle(QuranRepository.surahName(ayah.surah), arNum(ayah.verse));
    final bookmarked = settings.bookmarks.contains(ayah.page);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.play_circle_outline, color: AppColors.gold),
              title: Text(t.listenFromVerse),
              subtitle: Text(_recitation.reciter.name),
              onTap: () {
                Navigator.pop(sheetContext);
                _recitation.playFrom(ayah.surah, ayah.verse);
              },
            ),
            ListTile(
              leading: const Icon(Icons.copy_outlined),
              title: Text(t.copyVerse),
              onTap: () {
                Navigator.pop(sheetContext);
                Clipboard.setData(ClipboardData(text: '$text\n[$title]'));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.copied)));
              },
            ),
            ListTile(
              leading: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border),
              title: Text(bookmarked ? t.removeBookmark : t.addBookmark),
              onTap: () {
                Navigator.pop(sheetContext);
                settings.toggleBookmark(ayah.page);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).settings;
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([settings, _recitation]),
      builder: (context, _) {
        final bookmarked = settings.bookmarks.contains(_page);
        final playing = _recitation.isActive;
        return Scaffold(
          backgroundColor: theme.brightness == Brightness.dark ? AppColors.night : AppColors.paper,
          body: Stack(
            children: [
              GestureDetector(
                onTap: _toggleChrome,
                // The mushaf turns pages right to left in every app language.
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: QuranRepository.totalPages,
                    onPageChanged: (i) => _onPage(i + 1),
                    itemBuilder: (context, i) => _MushafPage(
                      page: i + 1,
                      fontSize: settings.fontSize,
                      highlight: _recitation.current,
                      bottomPadding: playing ? 160 : 80,
                      onVerseTap: _onVerseTap,
                    ),
                  ),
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
                  playing: playing,
                  onPlay: _playPage,
                  onBookmark: () => settings.toggleBookmark(_page),
                  onSettings: () => _showReaderSettings(context),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (playing) RecitationPlayerBar(controller: _recitation),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      child: _chrome
                          ? _BottomBar(page: _page)
                          : SizedBox(width: double.infinity, height: playing ? MediaQuery.paddingOf(context).bottom : 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showReaderSettings(BuildContext context) {
    final settings = AppScope.read(context).settings;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => ListenableBuilder(
        listenable: Listenable.merge([settings, _recitation]),
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32).safeBottom(context),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.fontSize, style: Theme.of(context).textTheme.titleMedium),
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
                title: Text(context.l10n.nightMode),
                subtitle: Text(context.l10n.nightModeHint),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (v) => settings.setThemeMode(v ? ThemeMode.dark : ThemeMode.light),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.record_voice_over_outlined),
                title: Text(context.l10n.reciter),
                subtitle: Text(_recitation.reciter.name),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => showReciterPicker(context, _recitation),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.download_for_offline_outlined),
                title: Text(context.l10n.downloadedRecitations),
                subtitle: Text(context.l10n.listenOffline),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => openDownloads(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MushafPage extends StatefulWidget {
  const _MushafPage({
    required this.page,
    required this.fontSize,
    required this.highlight,
    required this.bottomPadding,
    required this.onVerseTap,
  });

  final int page;
  final double fontSize;
  final AyahRef? highlight;
  final double bottomPadding;
  final ValueChanged<AyahRef> onVerseTap;

  @override
  State<_MushafPage> createState() => _MushafPageState();
}

class _MushafPageState extends State<_MushafPage> {
  late final List<PageSegment> _segments = QuranRepository.segments(widget.page);
  final Map<AyahRef, TapGestureRecognizer> _recognizers = {};

  TapGestureRecognizer _recognizer(AyahRef ayah) {
    return _recognizers.putIfAbsent(
      ayah,
      () => TapGestureRecognizer()..onTap = () => widget.onVerseTap(ayah),
    );
  }

  @override
  void dispose() {
    for (final r in _recognizers.values) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTheme.quran(context, size: widget.fontSize);
    final highlightColor = AppColors.gold.withValues(alpha: 0.28);
    final short = widget.page <= 2;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 72, 20, widget.bottomPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final s in _segments) ...[
              if (s.startsSurah) _SurahHeader(surah: s.surah),
              if (s.startsSurah && QuranRepository.showBasmala(s.surah))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(QuranRepository.basmala, textAlign: TextAlign.center, style: base),
                ),
              Text.rich(
                TextSpan(
                  children: [
                    for (var v = s.start; v <= s.end; v++)
                      _verseSpan(AyahRef(s.surah, v), base, highlightColor),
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

  TextSpan _verseSpan(AyahRef ayah, TextStyle base, Color highlightColor) {
    final background = widget.highlight == ayah ? (Paint()..color = highlightColor) : null;
    final recognizer = _recognizer(ayah);
    return TextSpan(
      children: [
        TextSpan(
          text: '${QuranRepository.verse(ayah.surah, ayah.verse)} ',
          recognizer: recognizer,
          style: background == null ? null : base.copyWith(background: background),
        ),
        TextSpan(
          text: '${QuranRepository.verseEnd(ayah.verse)} ',
          recognizer: recognizer,
          style: base.copyWith(color: AppColors.gold, background: background),
        ),
      ],
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final int surah;

  @override
  Widget build(BuildContext context) {
    final info = QuranRepository.surahs[surah - 1];
    // The page is right to left; the labels follow the app's language.
    return Directionality(
      textDirection: AppLang.isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold, width: 1.2),
        color: AppColors.gold.withValues(alpha: 0.08),
      ),
      child: Row(
        children: [
          Text(info.isMakki ? context.l10n.makki : context.l10n.madani, style: Theme.of(context).textTheme.bodySmall),
          Expanded(
            child: Text(
              'سورة ${QuranRepository.surahNameArabic(surah)}',
              textAlign: TextAlign.center,
              style: AppTheme.quran(context, size: 22).copyWith(height: 1.4),
            ),
          ),
          Text(context.l10n.versesCount(arNum(info.versesCount)), style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.page,
    required this.bookmarked,
    required this.playing,
    required this.onPlay,
    required this.onBookmark,
    required this.onSettings,
  });

  final int page;
  final bool bookmarked;
  final bool playing;
  final VoidCallback onPlay;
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
                  context.l10n.surahName(QuranRepository.pageTitle(page)),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              if (!playing)
                IconButton(
                  tooltip: context.l10n.listenToPage,
                  onPressed: onPlay,
                  icon: const Icon(Icons.headphones_outlined),
                ),
              IconButton(
                tooltip: context.l10n.bookmark,
                onPressed: onBookmark,
                icon: Icon(bookmarked ? Icons.bookmark : Icons.bookmark_border, color: AppColors.gold),
              ),
              IconButton(
                tooltip: context.l10n.readingSettings,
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
                Text(context.l10n.juzN(arNum(QuranRepository.juzOfPage(page)))),
                const Spacer(),
                if (khatma.isActive && !khatma.notStartedYet)
                  Text(
                    context.l10n.wirdProgress(arNum(khatma.todayDone), arNum(khatma.todayTarget)),
                    style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w700),
                  ),
                const Spacer(),
                Text(context.l10n.pageN(arNum(page))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
