import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:rafiq_ramadan/core/data/reciters.dart';
import 'package:rafiq_ramadan/core/state/audio_download_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory root;
  final requested = <String>[];

  setUp(() async {
    root = await Directory.systemTemp.createTemp('rafiq_dl');
    requested.clear();
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() => root.delete(recursive: true));

  Future<AudioDownloadManager> manager({bool fail = false}) async {
    final client = MockClient((req) async {
      requested.add(req.url.path);
      return fail ? http.Response('', 404) : http.Response.bytes(List.filled(10, 1), 200);
    });
    final m = AudioDownloadManager(await SharedPreferences.getInstance(), client: client);
    await m.init(root: root);
    return m;
  }

  test('downloads a surah with basmala and plays local files', () async {
    final m = await manager();
    final reciter = reciters.first;

    m.download(reciter, 112);
    await m.waitForIdle();

    expect(m.isDownloaded(reciter.id, 112), isTrue);
    expect(requested.length, 5);
    expect(requested, contains('/data/${reciter.id}/001001.mp3'));
    for (var v = 1; v <= 4; v++) {
      expect(m.localFile(reciter.id, 112, v), isNotNull);
    }
    expect(m.basmalaFile(reciter.id), isNotNull);
    expect(await m.sizeOf(reciter.id), 50);

    await m.deleteSurah(reciter.id, 112);
    expect(m.isDownloaded(reciter.id, 112), isFalse);
    expect(m.localFile(reciter.id, 112, 1), isNull);
  });

  test('marks failed downloads for retry', () async {
    final m = await manager(fail: true);
    final reciter = reciters.first;

    m.download(reciter, 1);
    await m.waitForIdle();

    expect(m.isDownloaded(reciter.id, 1), isFalse);
    expect(m.hasFailed(reciter.id, 1), isTrue);
    expect(m.localFile(reciter.id, 1, 1), isNull);
  });

  test('completed surahs persist across restarts', () async {
    final m = await manager();
    m.download(reciters.first, 108);
    await m.waitForIdle();

    final again = AudioDownloadManager(await SharedPreferences.getInstance());
    await again.init(root: root);
    expect(again.isDownloaded(reciters.first.id, 108), isTrue);
    expect(again.downloadedCount(reciters.first.id), 1);
  });
}
