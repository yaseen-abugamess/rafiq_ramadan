import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_repository.dart';
import '../data/reciters.dart';
import '../data/verse_ranges.dart';
import 'verse_part_source.dart';

class _Job {
  _Job(this.reciter, this.surah);

  final Reciter reciter;
  final int surah;
  bool cancelled = false;

  String get key => '${reciter.id}:$surah';
}

class AudioDownloadManager extends ChangeNotifier {
  AudioDownloadManager(this._prefs, {http.Client? client}) : _client = client ?? http.Client() {
    _completed.addAll(_prefs.getStringList(_completedKey) ?? const []);
  }

  static const _completedKey = 'dl.completed';
  static const _parallel = 4;

  final SharedPreferences _prefs;
  final http.Client _client;
  final Set<String> _completed = {};
  final Set<String> _failed = {};
  final Map<String, int> _done = {};
  final List<_Job> _queue = [];
  Directory? _root;
  bool _running = false;

  Future<void> init({Directory? root}) async {
    _root = root ?? Directory('${(await getApplicationSupportDirectory()).path}/recitations');
  }

  @visibleForTesting
  Future<void> waitForIdle() async {
    while (_running || _queue.isNotEmpty) {
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
  }

  String _key(String reciterId, int surah) => '$reciterId:$surah';

  String _dir(String reciterId) => '${_root!.path}/$reciterId';

  String _path(String reciterId, int surah, int verse) {
    final s = surah.toString().padLeft(3, '0');
    final v = verse.toString().padLeft(3, '0');
    return '${_dir(reciterId)}/$s$v.mp3';
  }

  String _basmalaPath(String reciterId) => '${_dir(reciterId)}/basmala.mp3';

  File? localFile(String reciterId, int surah, int verse) => _existing(_path(reciterId, surah, verse));

  File? basmalaFile(String reciterId) => _existing(_basmalaPath(reciterId));

  File? _existing(String? path) {
    if (_root == null || path == null) return null;
    final f = File(path);
    return f.existsSync() ? f : null;
  }

  bool isDownloaded(String reciterId, int surah) => _completed.contains(_key(reciterId, surah));

  bool isQueued(String reciterId, int surah) => _queue.any((j) => j.key == _key(reciterId, surah) && !j.cancelled);

  bool hasFailed(String reciterId, int surah) => _failed.contains(_key(reciterId, surah));

  double progressOf(String reciterId, int surah) {
    final total = QuranRepository.surahs[surah - 1].versesCount;
    return (_done[_key(reciterId, surah)] ?? 0) / total;
  }

  int downloadedCount(String reciterId) => _completed.where((k) => k.startsWith('$reciterId:')).length;

  int queuedCount(String reciterId) => _queue.where((j) => j.reciter.id == reciterId && !j.cancelled).length;

  void download(Reciter reciter, int surah) {
    if (isDownloaded(reciter.id, surah) || isQueued(reciter.id, surah)) return;
    _failed.remove(_key(reciter.id, surah));
    _queue.add(_Job(reciter, surah));
    notifyListeners();
    _run();
  }

  void downloadAll(Reciter reciter) {
    for (var s = 1; s <= QuranRepository.surahs.length; s++) {
      if (!isDownloaded(reciter.id, s) && !isQueued(reciter.id, s)) {
        _failed.remove(_key(reciter.id, s));
        _queue.add(_Job(reciter, s));
      }
    }
    notifyListeners();
    _run();
  }

  void cancel(String reciterId, int surah) {
    final key = _key(reciterId, surah);
    for (final j in _queue.where((j) => j.key == key)) {
      j.cancelled = true;
    }
    _queue.removeWhere((j) => j.key == key && j != _queue.firstOrNull);
    _done.remove(key);
    notifyListeners();
  }

  void cancelAll(String reciterId) {
    for (final j in _queue.where((j) => j.reciter.id == reciterId)) {
      j.cancelled = true;
      _done.remove(j.key);
    }
    final active = _queue.firstOrNull;
    _queue.removeWhere((j) => j.reciter.id == reciterId && j != active);
    notifyListeners();
  }

  Future<void> deleteSurah(String reciterId, int surah) async {
    cancel(reciterId, surah);
    final count = QuranRepository.surahs[surah - 1].versesCount;
    for (var v = 1; v <= count; v++) {
      final f = localFile(reciterId, surah, v);
      if (f != null) await f.delete();
    }
    _completed.remove(_key(reciterId, surah));
    await _saveCompleted();
  }

  Future<void> deleteReciter(String reciterId) async {
    cancelAll(reciterId);
    final dir = Directory(_dir(reciterId));
    if (await dir.exists()) await dir.delete(recursive: true);
    _completed.removeWhere((k) => k.startsWith('$reciterId:'));
    _failed.removeWhere((k) => k.startsWith('$reciterId:'));
    await _saveCompleted();
  }

  Future<int> sizeOf(String reciterId) async {
    if (_root == null) return 0;
    final dir = Directory(_dir(reciterId));
    if (!await dir.exists()) return 0;
    var total = 0;
    await for (final e in dir.list()) {
      if (e is File) total += await e.length();
    }
    return total;
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    while (_queue.isNotEmpty) {
      final job = _queue.first;
      if (!job.cancelled) await _downloadSurah(job);
      _queue.remove(job);
      notifyListeners();
    }
    _running = false;
  }

  Future<void> _downloadSurah(_Job job) async {
    final id = job.reciter.id;
    await Directory(_dir(id)).create(recursive: true);

    final count = QuranRepository.surahs[job.surah - 1].versesCount;
    final items = <(VerseAudio audio, String path)>[
      for (var v = 1; v <= count; v++) (job.reciter.audio(job.surah, v), _path(id, job.surah, v)),
      if (QuranRepository.showBasmala(job.surah)) (job.reciter.basmala, _basmalaPath(id)),
    ];

    _done[job.key] = 0;
    var next = 0;
    var failed = false;

    Future<void> worker() async {
      while (!job.cancelled) {
        final i = next++;
        if (i >= items.length) return;
        final ok = await _fetch(items[i].$1, items[i].$2);
        if (!ok) failed = true;
        if (i < count) {
          _done[job.key] = (_done[job.key] ?? 0) + 1;
          notifyListeners();
        }
      }
    }

    await Future.wait(List.generate(_parallel, (_) => worker()));

    if (job.cancelled) {
      _done.remove(job.key);
      return;
    }
    if (failed) {
      _failed.add(job.key);
    } else {
      _completed.add(job.key);
      await _saveCompleted();
    }
    _done.remove(job.key);
  }

  Future<bool> _fetch(VerseAudio audio, String path) async {
    if (File(path).existsSync()) return true;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final bytes = await _bytes(audio);
        if (bytes == null) continue;
        final tmp = File('$path.part');
        await tmp.writeAsBytes(bytes, flush: true);
        await tmp.rename(path);
        return true;
      } catch (_) {}
    }
    return false;
  }

  Future<List<int>?> _bytes(VerseAudio audio) async {
    if (!audio.isPart) {
      final res = await _client.get(audio.uri).timeout(const Duration(seconds: 30));
      return res.statusCode == 200 && res.bodyBytes.isNotEmpty ? res.bodyBytes : null;
    }
    // The long verses of these reciters take several megabytes: allow for a slow connection.
    final limit = Duration(seconds: 30 + audio.length! ~/ 25000);
    final bytes = await (() async => (await requestVersePart(_client, audio)).stream.toBytes())().timeout(limit);
    return bytes.length == audio.length ? bytes : null;
  }

  /// Bytes still to download for the whole Quran, when the reciter's sizes are known.
  int? remainingSize(Reciter reciter) {
    var total = 0;
    for (var s = 1; s <= QuranRepository.surahs.length; s++) {
      final size = reciter.surahSize(s);
      if (size == null) return null;
      if (!isDownloaded(reciter.id, s)) total += size;
    }
    return total;
  }

  Future<void> _saveCompleted() async {
    await _prefs.setStringList(_completedKey, _completed.toList());
    notifyListeners();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }
}
