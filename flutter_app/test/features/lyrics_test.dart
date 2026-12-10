import 'package:flutter_test/flutter_test.dart';
import 'package:resonance/features/lyrics/lyrics.dart';

import '../support/fakes.dart';

void main() {
  test('parses timed lines, repeated stamps and metadata', () {
    final lyrics = parseLrc('''
[ar:Someone]
[ti:Something]
[00:12.50]First line
[00:05.00][01:00.00]Chorus
[00:20]Third
''');
    expect(lyrics, isA<TimedLyrics>());
    final lines = (lyrics as TimedLyrics).lines;
    expect(lines.map((l) => l.text), [
      'Chorus',
      'First line',
      'Third',
      'Chorus',
    ]);
    expect(lines[1].time, const Duration(seconds: 12, milliseconds: 500));
    expect(lines.last.time, const Duration(minutes: 1));
  });

  test('applies the offset tag', () {
    final lyrics = parseLrc('[offset:+500]\n[00:10.00]Line') as TimedLyrics;
    expect(
      lyrics.lines.single.time,
      const Duration(seconds: 9, milliseconds: 500),
    );
  });

  test('finds the line for a position', () {
    final lyrics = parseLrc('[00:01]a\n[00:05]b\n[00:09]c') as TimedLyrics;
    expect(lyrics.indexAt(Duration.zero), -1);
    expect(lyrics.indexAt(const Duration(seconds: 1)), 0);
    expect(lyrics.indexAt(const Duration(seconds: 7)), 1);
    expect(lyrics.indexAt(const Duration(minutes: 3)), 2);
  });

  test('falls back to plain text or unavailable', () {
    expect(parseLrc('Just words\nMore words'), isA<PlainLyrics>());
    expect(parseLrc('[ar:x]\n\n'), isA<LyricsUnavailable>());
  });

  test('the default source reports lyrics as unavailable', () async {
    final result = await const UnavailableLyricsSource().lyricsFor(
      testSong('x'),
    );
    expect(result, isA<LyricsUnavailable>());
  });
}
