import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/quran_repository.dart';
export '../data/quran_repository.dart' show AyahRef;
import '../data/reciters.dart';
import '../utils/arabic.dart';
import 'audio_download_manager.dart';
import 'khatma_controller.dart';
import 'verse_part_source.dart';
import 'wird_listening.dart';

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
      _player.positionStream.listen(_onPosition),
      _player.playerStateStream.listen(_onState),
      _player.errorStream.listen((_) => _fail()),
    ];
  }

  static const repeatOptions = [1, 2, 3, 5];

  final SharedPreferences _prefs;
  final AudioDownloadManager _downloads;
  final AudioPlayer _player = AudioPlayer();
  final http.Client _client = http.Client();
  late final List<StreamSubscription<dynamic>> _subs;

  late Reciter _reciter;
  late int _repeat;
  List<_Track> _tracks = const [];
  AyahRef? _current;
  bool _active = false;
  bool _loading = false;
  String? _error;
  WirdListening? _wird;
  int _index = 0;

  /// How much of each track has been played, from 0 to 1.
  final Map<int, double> _played = {};

  Reciter get reciter => _reciter;
  int get repeat => _repeat;
  AyahRef? get current => _current;
  bool get isActive => _active;
  bool get isLoading => _loading;
  bool get isPlaying => _player.playing;
  String? get error => _error;

  /// Set while playing today's khatma wird; its pages count as they are heard.
  WirdListening? get wird => _wird;

  Future<void> playFrom(int surah, int verse) {
    _wird = null;
    return _play(surah, verse);
  }

  /// Plays today's wird from where the khatma stopped, and stops at its end.
  Future<void> playWird(KhatmaController khatma) async {
    final wird = WirdListening(khatma);
    if (wird.isDone) return;
    _wird = wird;
    return _play(wird.start.surah, wird.start.verse);
  }

  Future<void> _play(int surah, int verse) async {
    _error = null;
    _active = true;
    _loading = true;
    _current = AyahRef(surah, verse);
    notifyListeners();

    var count = QuranRepository.surahs[surah - 1].versesCount;
    final end = _wird?.end;
    if (end != null && end.surah == surah && end.verse >= verse) count = end.verse;
    final tracks = <_Track>[
      if (verse == 1 && QuranRepository.showBasmala(surah))
        _Track(AyahRef(surah, 1), basmala: true),
      for (var v = verse; v <= count; v++)
        for (var r = 0; r < _repeat; r++) _Track(AyahRef(surah, v)),
    ];
    _tracks = tracks;
    _index = 0;
    _played.clear();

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
    final audio = t.basmala ? _reciter.basmala : _reciter.audio(t.ayah.surah, t.ayah.verse);
    return audio.isPart ? VersePartSource(_client, audio, tag: tag) : AudioSource.uri(audio.uri, tag: tag);
  }

  void _onIndex(int? index) {
    if (index == null || index >= _tracks.length) return;
    final previous = _index;
    _index = index;
    if (!_loading && index == previous + 1 && _markHeard(previous)) {
      stop();
      return;
    }
    final t = _tracks[index];
    _current = t.ayah;
    notifyListeners();
  }

  void _onPosition(Duration position) {
    final duration = _player.duration;
    final index = _player.currentIndex;
    if (_wird == null || _loading || index == null || duration == null || duration == Duration.zero) return;
    final ratio = position.inMilliseconds / duration.inMilliseconds;
    if (ratio > (_played[index] ?? 0)) _played[index] = ratio;
  }

  /// Tells the wird that a track ended. Skipped tracks (from the lock screen, for
  /// example) and verses about to be repeated do not count. Returns true when the wird is done.
  bool _markHeard(int index) {
    final wird = _wird;
    if (wird == null || index >= _tracks.length) return false;
    final track = _tracks[index];
    final repeats = index + 1 < _tracks.length && _tracks[index + 1].ayah == track.ayah;
    if (track.basmala || repeats || (_played[index] ?? 0) < 0.6) return wird.isDone;
    return wird.heard(track.ayah);
  }

  void _onState(PlayerState state) {
    if (state.processingState == ProcessingState.completed && _active) {
      if (_loading) return;
      final last = _tracks.isEmpty ? null : _tracks.last.ayah;
      if (_wird != null && last != null) {
        if (_markHeard(_tracks.length - 1) || _wird!.isLast(last)) {
          stop();
        } else {
          _play(last.next.surah, last.next.verse);
        }
        return;
      }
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
        return _play(_current!.surah, _current!.verse);
      }
      await _player.play();
    }
  }

  Future<void> next() async {
    final c = _current;
    if (c == null) return;
    final count = QuranRepository.surahs[c.surah - 1].versesCount;
    if (c.verse < count) return _jumpTo(AyahRef(c.surah, c.verse + 1));
    if (c.surah < 114) return _play(c.surah + 1, 1);
  }

  Future<void> previous() async {
    final c = _current;
    if (c == null) return;
    if (c.verse > 1) return _jumpTo(AyahRef(c.surah, c.verse - 1));
    if (c.surah > 1) {
      return _play(
        c.surah - 1,
        QuranRepository.surahs[c.surah - 2].versesCount,
      );
    }
  }

  Future<void> _jumpTo(AyahRef target) async {
    final index = _tracks.indexWhere((t) => !t.basmala && t.ayah == target);
    if (index == -1) return _play(target.surah, target.verse);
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
      await _play(c.surah, c.verse);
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
    _wird = null;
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
    _client.close();
    super.dispose();
  }
}
