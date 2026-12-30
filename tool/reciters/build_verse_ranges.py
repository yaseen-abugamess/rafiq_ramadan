#!/usr/bin/env python3
"""Builds assets/data/verses_<reciter>.bin: where each verse sits inside the surah files of mp3quran.net.

The site has one constant-bitrate MP3 per surah and the start and end time of every verse. A verse is
therefore a byte range of the file, which the app asks for on its own, like the one-file-per-verse source.

Format, big-endian uint32: for each surah the size of its file, then (start, end) of each verse, end exclusive.
Last comes the (start, end) of the basmala that opens surah 112, used before every surah.
Every range starts on an MP3 frame. The arithmetic is checked against real bytes in three places of each file.

Usage: build_verse_ranges.py CACHE_DIR [reciter ...]
"""
import concurrent.futures, json, os, re, struct, subprocess, sys

# Folder on the site: id of its verse timings, then two times in ms found by looking at the sound:
# where the basmala starts in surah 1, after the isti'adha that the site counts as part of the verse,
# and where it starts in surah 112, after the opening silence.
RECITERS = {'zain-ahmad': (13, 3500, 100), 'khalid-jalil': (20, 3900, 900)}
BASMALA_SURAH = 112
AUDIO = 'https://cdn.mp3quran.net/audio/{}/r1/{:03d}.mp3'
TIMING = 'https://www.mp3quran.net/api/v3/ayat_timing?surah={}&read={}'
OUT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'data')
LONG_PAUSE = 1500  # ms; longer gaps hold a repeated phrase or a break, so they are left out
MPEG1 = [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320]
MPEG2 = [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160]


def curl(url, first=None, last=None):
    """The body and, for a range, the size of the whole file."""
    args = ['curl', '-sS', '--fail', '-m', '25', '--retry', '3', '--retry-all-errors', '-w', '\\n%header{content-range}']
    if first is not None:
        args += ['-r', f'{first}-{last}']
    out = subprocess.run(args + [url], capture_output=True, check=True).stdout
    body, _, content_range = out.rpartition(b'\n')
    return body, int(content_range.rsplit(b'/')[-1]) if first is not None else None


def cached(path, load):
    if not os.path.exists(path):
        data = load()
        with open(path + '.part', 'wb') as f:
            f.write(data)
        os.rename(path + '.part', path)
    with open(path, 'rb') as f:
        return f.read()


def header(b, i):
    """(length, kbps, sample rate, samples) of the frame at i, or None."""
    if i + 4 > len(b) or b[i] != 0xFF or b[i + 1] & 0xE0 != 0xE0:
        return None
    version, layer = (b[i + 1] >> 3) & 3, (b[i + 1] >> 1) & 3
    rate, freq, pad = b[i + 2] >> 4, (b[i + 2] >> 2) & 3, (b[i + 2] >> 1) & 1
    if version == 1 or layer != 1 or rate in (0, 15) or freq == 3:
        return None
    kbps = (MPEG1 if version == 3 else MPEG2)[rate]
    hz = [44100, 48000, 32000][freq] // {3: 1, 2: 2, 0: 4}[version]
    samples = 1152 if version == 3 else 576
    return samples // 8 * kbps * 1000 // hz + pad, kbps, hz, samples


def surah_ranges(reciter, surah, cache):
    read, fatiha_start, basmala_start = RECITERS[reciter]
    url = AUDIO.format(reciter, surah)

    def load_head():
        start, size = curl(url, 0, 9)
        tag = 10 + (start[6] << 21 | start[7] << 14 | start[8] << 7 | start[9]) if start[:3] == b'ID3' else 0
        return struct.pack('>II', size, tag) + curl(url, tag, tag + 65535)[0]

    head = cached(f'{cache}/{reciter}_{surah:03d}.head', load_head)
    timing = json.loads(cached(f'{cache}/{reciter}_{surah:03d}.json', lambda: curl(TIMING.format(surah, read))[0]))
    verses = sorted((v for v in timing if v['ayah'] > 0), key=lambda v: v['ayah'])
    assert [v['ayah'] for v in verses] == list(range(1, len(verses) + 1)), 'verse numbers'
    if surah == 1:
        verses[0]['start_time'] = fatiha_start
    size, tag = struct.unpack('>II', head[:8])
    b = head[8:]

    i = next(i for i in range(len(b)) if (h := header(b, i)) and header(b, i + h[0]))
    if b[i:i + 200].find(b'Info') >= 0 or b[i:i + 200].find(b'Xing') >= 0:
        i += header(b, i)[0]  # a frame that only describes the file
    origin, (_, kbps, hz, samples) = tag + i, header(b, i)
    starts = []
    while h := header(b, i):
        assert h[1:] == (kbps, hz, samples), 'bitrate changes'
        starts.append(tag + i)
        i += h[0]

    # Frame n of a constant-bitrate file starts at floor((n * bits + phase) / hz).
    unit = samples // 8 * kbps * 1000
    low, high = 0, hz - 1
    for n, at in enumerate(starts):
        low, high = max(low, (at - origin) * hz - n * unit), min(high, (at - origin + 1) * hz - 1 - n * unit)
    assert low <= high, 'frame spacing'
    frame_at = lambda n: origin + (n * unit + low) // hz
    frame_of = lambda ms: ms * hz // (samples * 1000)

    ranges = []
    for v, following in zip(verses, verses[1:] + [None]):
        # One frame early: the first one decoded needs the one before it.
        first = max(0, frame_of(v['start_time']) - 1)
        pause = following['start_time'] - v['end_time'] if following else LONG_PAUSE + 1
        end = following['start_time'] if pause <= LONG_PAUSE else v['end_time'] + 400
        ranges.append((frame_at(first), min(size, frame_at(frame_of(end)))))
    assert all(a < b for a, b in ranges), 'empty verse'
    assert all(x[0] < y[0] for x, y in zip(ranges, ranges[1:])), 'order'

    for at in {ranges[len(ranges) // 2][0], ranges[len(ranges) * 3 // 4][0], ranges[-1][0]}:
        probe = cached(f'{cache}/{reciter}_{surah:03d}_{at}.probe', lambda: curl(url, at, at + 2999)[0])
        h = header(probe, 0)
        assert h and h[1:] == (kbps, hz, samples) and header(probe, h[0]), f'no frame at {at}'
    basmala = (frame_at(max(0, frame_of(basmala_start) - 1)), ranges[0][0])
    data = struct.pack('>I', size) + b''.join(struct.pack('>II', *r) for r in ranges)
    return data, len(ranges), struct.pack('>II', *basmala)


def main():
    cache = sys.argv[1]
    os.makedirs(cache, exist_ok=True)
    for reciter in sys.argv[2:] or RECITERS:
        with concurrent.futures.ThreadPoolExecutor(8) as pool:
            jobs = [pool.submit(surah_ranges, reciter, s, cache) for s in range(1, 115)]
        failed = [(s, repr(j.exception())) for s, j in enumerate(jobs, 1) if j.exception()]
        if failed:
            print(reciter, 'FAILED', failed)
            continue
        count = sum(j.result()[1] for j in jobs)
        assert count == 6236, count
        path = f'{OUT}/verses_{reciter.replace("-", "_")}.bin'
        with open(path, 'wb') as f:
            f.write(b''.join(j.result()[0] for j in jobs) + jobs[BASMALA_SURAH - 1].result()[2])
        print(reciter, count, 'verses', os.path.getsize(path), 'bytes')


main()
