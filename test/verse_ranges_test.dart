import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rafiq_ramadan/core/data/quran_repository.dart';
import 'package:rafiq_ramadan/core/data/reciters.dart';
import 'package:rafiq_ramadan/core/data/verse_ranges.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:rafiq_ramadan/core/state/verse_part_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(VerseRanges.load);

  final bySurah = reciters.where((r) => r.surahFolder != null).toList();

  /// Answers like the site: byte n of a file is n % 251.
  http.StreamedResponse serve(http.BaseRequest request, int fileSize) {
    final range = RegExp(r'^bytes=(\d+)-(\d+)$').firstMatch(request.headers['Range']!)!;
    final (from, to) = (int.parse(range[1]!), int.parse(range[2]!));
    return http.StreamedResponse(
      Stream.value([for (var i = from; i <= to; i++) i % 251]),
      206,
      headers: {'content-range': 'bytes $from-$to/$fileSize'},
    );
  }

  test('every verse is a sensible part of its surah file', () {
    expect(bySurah.map((r) => r.arabicName), ['الزين محمد أحمد', 'خالد الجليل']);
    for (final reciter in bySurah) {
      for (final surah in QuranRepository.surahs) {
        var previous = -1;
        for (var v = 1; v <= surah.versesCount; v++) {
          final audio = reciter.audio(surah.number, v);
          expect(audio.start, greaterThan(previous), reason: '${reciter.id} ${surah.number}:$v');
          expect(audio.length, greaterThan(3000), reason: '${reciter.id} ${surah.number}:$v');
          expect(audio.end, lessThanOrEqualTo(audio.fileSize!));
          previous = audio.start;
        }
      }
      // The basmala ends where surah 112 begins, and is not the site's 1:1, which opens with the isti'adha.
      expect(reciter.basmala.uri, reciter.audio(112, 1).uri);
      expect(reciter.basmala.end, reciter.audio(112, 1).start);
      expect(reciter.audio(1, 1).start, greaterThan(40000));
      expect(reciter.surahSize(2), greaterThan(70000000));
    }
    expect(reciters.first.surahSize(2), isNull);
  });

  test('the player gets exactly the bytes it asks for', () async {
    final audio = bySurah.first.audio(112, 2);
    final client = MockClient.streaming((request, _) async => serve(request, audio.fileSize!));
    final source = VersePartSource(client, audio);

    final probe = await source.request(0, 2);
    expect((probe.offset, probe.contentLength, probe.sourceLength), (0, 2, audio.length));
    expect(await probe.stream.expand((b) => b).toList(), [audio.start % 251, (audio.start + 1) % 251]);

    final whole = await source.request();
    expect(whole.offset, isNull);
    final bytes = await whole.stream.expand((b) => b).toList();
    expect(bytes.length, audio.length);
    expect(bytes.last, (audio.end! - 1) % 251);
  });

  group('downloads', () {
    late Directory root;
    setUp(() async {
      root = await Directory.systemTemp.createTemp('rafiq_ranges');
      SharedPreferences.setMockInitialValues({});
    });
    tearDown(() => root.delete(recursive: true));

    Future<AudioDownloadManager> manager(http.StreamedResponse Function(http.BaseRequest) answer) async {
      final client = MockClient.streaming((request, _) async => answer(request));
      final m = AudioDownloadManager(await SharedPreferences.getInstance(), client: client);
      await m.init(root: root);
      return m;
    }

    test('save each verse on its own', () async {
      final reciter = bySurah.last;
      final m = await manager((request) {
        final surah = int.parse(request.url.pathSegments.last.split('.').first);
        return serve(request, reciter.audio(surah, 1).fileSize!);
      });
      final before = m.remainingSize(reciter)!;
      m.download(reciter, 112);
      await m.waitForIdle();

      expect(m.isDownloaded(reciter.id, 112), isTrue);
      for (var v = 1; v <= 4; v++) {
        expect(m.localFile(reciter.id, 112, v)!.lengthSync(), reciter.audio(112, v).length);
      }
      expect(m.basmalaFile(reciter.id)!.lengthSync(), reciter.basmala.length);
      expect(before - m.remainingSize(reciter)!, reciter.surahSize(112));
    });

    test('fail when the file on the site has changed', () async {
      final m = await manager((request) => serve(request, 12345));
      m.download(bySurah.first, 112);
      await m.waitForIdle();
      expect(m.hasFailed(bySurah.first.id, 112), isTrue);
      expect(m.localFile(bySurah.first.id, 112, 1), isNull);
    });
  });
}
