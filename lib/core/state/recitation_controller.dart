import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_repository.dart';
import '../data/reciters.dart';
import '../utils/arabic.dart';
import 'audio_download_manager.dart';

class AyahRef {
  const AyahRef(this.surah, this.verse);

  final int surah;
  final int verse;

  int get page => QuranRepository.pageOf(surah, verse);

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surah == surah && other.verse == verse;

  @override
  int get hashCode => Object.hash(surah, verse);
}

class _Track {
  const _Track(this.ayah, {this.basmala = false});

  final AyahRef ayah;
  final bool basmala;
}

class RecitationController extends ChangeNotifier {
  RecitationController(this._prefs, this._downloads) {
    _reciter = reciterById(_prefs.getString('audio.reciter'));
    _repeat = _prefs.getInt('audio.repeat') ?? 1;
    _subs = [
      _player.currentIndexStream.listen(_onIndex),
      _player.playerStateStream.listen(_onState),
      _player.errorStream.listen((_) => _fail()),
    ];
  }

  static const repeatOptions = [1, 2, 3, 5];

  final SharedPreferences _prefs;
  final AudioDownloadManager _downloads;
  final AudioPlayer _player = AudioPlayer();
  late final List<StreamSubscription<dynamic>> _subs;

  late Reciter _reciter;
  late int _repeat;
  List<_Track> _tracks = const [];
  AyahRef? _current;
  bool _active = false;
  bool _loading = false;
  String? _error;

  Reciter get reciter => _reciter;
  int get repeat => _repeat;
  AyahRef? get current => _current;
  bool get isActive => _active;
  bool get isLoading => _loading;
  bool get isPlaying => _player.playing;
  String? get error => _error;

  Future<void> playFrom(int surah, int verse) async {
    _error = null;
    _active = true;
    _loading = true;
    _current = AyahRef(surah, verse);
    notifyListeners();

    final count = QuranRepository.surahs[surah - 1].versesCount;
    final tracks = <_Track>[
      if (verse == 1 && QuranRepository.showBasmala(surah))
        _Track(AyahRef(surah, 1), basmala: true),
      for (var v = verse; v <= count; v++)
        for (var r = 0; r < _repeat; r++) _Track(AyahRef(surah, v)),
    ];
    _tracks = tracks;

    try {
      await _player.setAudioSources(
        tracks.map(_source).toList(),
        initialIndex: 0,
      );
      unawaited(_player.play());
    } catch (_) {
      _fail();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  AudioSource _source(_Track t) {
    final name = QuranRepository.surahName(t.ayah.surah);
    final tr = AppLang.tr;
    final tag = MediaItem(
      id: '${t.ayah.surah}:${t.ayah.verse}:${t.basmala}',
      title: t.basmala ? tr.mediaBasmala(name) : tr.verseTitle(name, arNum(t.ayah.verse)),
      album: tr.appName,
      artist: _reciter.name,
    );
    final local = t.basmala
        ? _downloads.basmalaFile(_reciter.id)
        : _downloads.localFile(_reciter.id, t.ayah.surah, t.ayah.verse);
    if (local != null) return AudioSource.file(local.path, tag: tag);
    final url = t.basmala
        ? _reciter.url(1, 1)
        : _reciter.url(t.ayah.surah, t.ayah.verse);
    return AudioSource.uri(Uri.parse(url), tag: tag);
  }

  void _onIndex(int? index) {
    if (index == null || index >= _tracks.length) return;
    final t = _tracks[index];
    _current = t.ayah;
    notifyListeners();
  }

  void _onState(PlayerState state) {
    if (state.processingState == ProcessingState.completed && _active) {
      final last = _tracks.isEmpty ? null : _tracks.last.ayah;
      if (last != null && last.surah < 114) {
        playFrom(last.surah + 1, 1);
        return;
      }
      stop();
      return;
    }
    notifyListeners();
  }

  void _fail() {
    _error = AppLang.tr.playbackError;
    _loading = false;
    notifyListeners();
  }

  void clearError() => _error = null;

  Future<void> toggle() async {
    if (!_active) return;
    if (_player.playing) {
      await _player.pause();
    } else {
      if (_error != null && _current != null) {
        return playFrom(_current!.surah, _current!.verse);
      }
      await _player.play();
    }
  }

  Future<void> next() async {
    final c = _current;
    if (c == null) return;
    final count = QuranRepository.surahs[c.surah - 1].versesCount;
    if (c.verse < count) return _jumpTo(AyahRef(c.surah, c.verse + 1));
    if (c.surah < 114) return playFrom(c.surah + 1, 1);
  }

  Future<void> previous() async {
    final c = _current;
    if (c == null) return;
    if (c.verse > 1) return _jumpTo(AyahRef(c.surah, c.verse - 1));
    if (c.surah > 1) {
      return playFrom(
        c.surah - 1,
        QuranRepository.surahs[c.surah - 2].versesCount,
      );
    }
  }

  Future<void> _jumpTo(AyahRef target) async {
    final index = _tracks.indexWhere((t) => !t.basmala && t.ayah == target);
    if (index == -1) return playFrom(target.surah, target.verse);
    await _player.seek(Duration.zero, index: index);
    if (!_player.playing) unawaited(_player.play());
  }

  Future<void> setReciter(Reciter reciter) async {
    _reciter = reciter;
    await _prefs.setString('audio.reciter', reciter.id);
    await _restartIfActive();
  }

  Future<void> setRepeat(int repeat) async {
    _repeat = repeat;
    await _prefs.setInt('audio.repeat', repeat);
    await _restartIfActive();
  }

  Future<void> _restartIfActive() async {
    final c = _current;
    if (_active && c != null) {
      await playFrom(c.surah, c.verse);
    } else {
      notifyListeners();
    }
  }

  @visibleForTesting
  void debugShow(AyahRef ayah) {
    _active = true;
    _current = ayah;
    notifyListeners();
  }

  Future<void> stop() async {
    _active = false;
    _current = null;
    _tracks = const [];
    await _player.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
