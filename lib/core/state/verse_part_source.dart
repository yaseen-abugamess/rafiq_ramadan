import 'package:http/http.dart' as http;
// ignore: experimental_member_use
import 'package:just_audio/just_audio.dart';

import '../data/verse_ranges.dart';

/// Asks for part of [audio], [from] (inclusive) to [to] (exclusive) counted from the verse's start.
/// Throws when the server's file is not the one the verse positions were made for.
Future<http.StreamedResponse> requestVersePart(http.Client client, VerseAudio audio, {int from = 0, int? to}) async {
  final request = http.Request('GET', audio.uri)
    ..headers['Range'] = 'bytes=${audio.start + from}-${audio.start + (to ?? audio.length!) - 1}';
  final response = await client.send(request);
  final total = response.headers['content-range']?.split('/').last;
  if (response.statusCode != 206 || total != '${audio.fileSize}') {
    await response.stream.listen(null).cancel();
    throw http.ClientException('Unexpected audio file (${response.statusCode}, $total)', audio.uri);
  }
  return response;
}

/// Plays one verse out of a surah file without fetching the rest of it.
// ignore: experimental_member_use
class VersePartSource extends StreamAudioSource {
  VersePartSource(this._client, this._audio, {super.tag});

  final http.Client _client;
  final VerseAudio _audio;

  @override
  // ignore: experimental_member_use
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final length = _audio.length!;
    final from = (start ?? 0).clamp(0, length - 1);
    final to = (end ?? length).clamp(from + 1, length);
    final response = await requestVersePart(_client, _audio, from: from, to: to);
    // ignore: experimental_member_use
    return StreamAudioResponse(
      sourceLength: length,
      contentLength: to - from,
      offset: start == null ? null : from,
      stream: response.stream,
      contentType: 'audio/mpeg',
    );
  }
}
