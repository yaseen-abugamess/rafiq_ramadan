import 'package:flutter/material.dart';

import '../../../core/data/quran_repository.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/state/audio_download_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/arabic.dart';
import '../../mushaf/view/recitation_widgets.dart';

String _sizeText(BuildContext context, int bytes) {
  final mb = bytes / 1048576;
  if (mb >= 1000) return context.l10n.gigabytes(arNum((mb / 1024).toStringAsFixed(1)));
  return context.l10n.megabytes(arNum(mb.toStringAsFixed(mb < 10 ? 1 : 0)));
}

void openDownloads(BuildContext context) {
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DownloadsView()));
}

class DownloadsView extends StatelessWidget {
  const DownloadsView({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final downloads = scope.downloads;
    final recitation = scope.recitation;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.downloadedRecitations)),
      body: ListenableBuilder(
        listenable: Listenable.merge([downloads, recitation]),
        builder: (context, _) {
          final reciter = recitation.reciter;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: _Summary(downloads: downloads),
                ),
              ),
              SliverList.separated(
                itemCount: QuranRepository.surahs.length,
                separatorBuilder: (_, _) => const Divider(indent: 16, endIndent: 16),
                itemBuilder: (context, i) {
                  final surah = QuranRepository.surahs[i];
                  final size = reciter.surahSize(surah.number);
                  final verses = context.l10n.versesCount(arNum(surah.versesCount));
                  return ListTile(
                    title: Text(context.l10n.surahName(surah.name)),
                    subtitle: Text(size == null ? verses : '$verses • ${_sizeText(context, size)}'),
                    trailing: _SurahAction(
                      downloads: downloads,
                      reciterId: reciter.id,
                      surah: surah.number,
                      onDownload: () => downloads.download(reciter, surah.number),
                    ),
                  );
                },
              ),
              SliverToBoxAdapter(child: SizedBox(height: 24 + MediaQuery.paddingOf(context).bottom)),
            ],
          );
        },
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.downloads});

  final AudioDownloadManager downloads;

  Future<bool> _confirm(BuildContext context, String title, String body, String action) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.dialogCancel)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
        ],
      ),
    );
    return ok == true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recitation = AppScope.of(context).recitation;
    final reciter = recitation.reciter;
    final downloaded = downloads.downloadedCount(reciter.id);
    final queued = downloads.queuedCount(reciter.id);
    final total = QuranRepository.surahs.length;
    final t = context.l10n;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => showReciterPicker(context, recitation),
              child: Row(
                children: [
                  const Icon(Icons.record_voice_over_outlined, color: AppColors.gold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(reciter.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Text(t.change, style: TextStyle(color: theme.colorScheme.primary)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(t.surahsDownloaded(arNum(downloaded), arNum(total))),
                const Spacer(),
                FutureBuilder<int>(
                  key: ValueKey('${reciter.id}:$downloaded'),
                  future: downloads.sizeOf(reciter.id),
                  builder: (context, snap) => Text(
                    snap.hasData ? _sizeText(context, snap.data!) : '',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: downloaded / total,
                minHeight: 8,
                color: AppColors.gold,
                backgroundColor: AppColors.gold.withValues(alpha: 0.15),
              ),
            ),
            const SizedBox(height: 14),
            if (queued > 0)
              OutlinedButton.icon(
                onPressed: () => downloads.cancelAll(reciter.id),
                icon: const Icon(Icons.stop_circle_outlined),
                label: Text(t.stopDownloads(arNum(queued))),
              )
            else if (downloaded < total)
              FilledButton.icon(
                onPressed: () async {
                  final size = downloads.remainingSize(reciter);
                  final ok = await _confirm(
                    context,
                    t.downloadAllQuestion,
                    size == null
                        ? t.downloadAllBody(reciter.name)
                        : t.downloadAllBodySize(reciter.name, _sizeText(context, size)),
                    t.download,
                  );
                  if (ok) downloads.downloadAll(reciter);
                },
                icon: const Icon(Icons.download),
                label: Text(t.downloadAll),
              ),
            if (downloaded > 0) ...[
              const SizedBox(height: 4),
              TextButton(
                onPressed: () async {
                  final ok = await _confirm(
                    context,
                    t.deleteDownloadsQuestion,
                    t.deleteDownloadsBody(reciter.name),
                    t.delete,
                  );
                  if (ok) downloads.deleteReciter(reciter.id);
                },
                child: Text(t.deleteReciterDownloads, style: TextStyle(color: theme.colorScheme.error)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SurahAction extends StatelessWidget {
  const _SurahAction({
    required this.downloads,
    required this.reciterId,
    required this.surah,
    required this.onDownload,
  });

  final AudioDownloadManager downloads;
  final String reciterId;
  final int surah;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    if (downloads.isDownloaded(reciterId, surah)) {
      return PopupMenuButton<void>(
        tooltip: context.l10n.downloaded,
        icon: const Icon(Icons.download_done, color: AppColors.gold),
        itemBuilder: (_) => [
          PopupMenuItem(
            onTap: () => downloads.deleteSurah(reciterId, surah),
            child: Text(context.l10n.deleteFromDevice),
          ),
        ],
      );
    }
    if (downloads.isQueued(reciterId, surah)) {
      final progress = downloads.progressOf(reciterId, surah);
      return IconButton(
        tooltip: context.l10n.cancel,
        onPressed: () => downloads.cancel(reciterId, surah),
        icon: SizedBox(
          width: 26,
          height: 26,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CircularProgressIndicator(
                value: progress == 0 ? null : progress,
                strokeWidth: 2.5,
                color: AppColors.gold,
              ),
              const Icon(Icons.close, size: 14),
            ],
          ),
        ),
      );
    }
    if (downloads.hasFailed(reciterId, surah)) {
      return IconButton(
        tooltip: context.l10n.downloadFailed,
        onPressed: onDownload,
        icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.error),
      );
    }
    return IconButton(tooltip: context.l10n.download, onPressed: onDownload, icon: const Icon(Icons.download_outlined));
  }
}
