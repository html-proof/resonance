import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/music.dart';

class LyricLine {
  const LyricLine(this.time, this.text);
  final Duration time;
  final String text;

  @override
  bool operator ==(Object other) =>
      other is LyricLine && other.time == time && other.text == text;

  @override
  int get hashCode => Object.hash(time, text);
}

/// Plain or time-synced lyrics.
sealed class Lyrics {
  const Lyrics();
}

class PlainLyrics extends Lyrics {
  const PlainLyrics(this.text);
  final String text;
}

class TimedLyrics extends Lyrics {
  const TimedLyrics(this.lines);
  final List<LyricLine> lines;

  /// Index of the line being sung at [position], or -1 before the first.
  int indexAt(Duration position) {
    var low = 0;
    var high = lines.length - 1;
    var result = -1;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (lines[mid].time <= position) {
        result = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return result;
  }
}

class LyricsUnavailable extends Lyrics {
  const LyricsUnavailable(this.reason);
  final String reason;
}

/// Parses LRC (`[mm:ss.xx] line`), including several timestamps per line
/// and the `[offset:+/-ms]` tag. Returns [PlainLyrics] when no line is
/// timed.
Lyrics parseLrc(String source) {
  final stamp = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
  final offsetTag = RegExp(r'^\[offset:\s*([+-]?\d+)\]', caseSensitive: false);
  var offset = Duration.zero;
  final lines = <LyricLine>[];
  final plain = <String>[];

  for (final raw in source.split(RegExp(r'\r?\n'))) {
    final line = raw.trim();
    final offsetMatch = offsetTag.firstMatch(line);
    if (offsetMatch != null) {
      offset = Duration(milliseconds: int.parse(offsetMatch.group(1)!));
      continue;
    }
    final matches = stamp.allMatches(line).toList();
    if (matches.isEmpty) {
      // Metadata tags such as [ar:...] are skipped; other text is kept.
      if (!RegExp(r'^\[[a-z]+:.*\]$', caseSensitive: false).hasMatch(line)) {
        plain.add(line);
      }
      continue;
    }
    final text = line.substring(matches.last.end).trim();
    for (final m in matches) {
      final minutes = int.parse(m.group(1)!);
      final seconds = int.parse(m.group(2)!);
      final fraction = m.group(3);
      final millis = fraction == null
          ? 0
          : int.parse(fraction.padRight(3, '0').substring(0, 3));
      var time = Duration(
        minutes: minutes,
        seconds: seconds,
        milliseconds: millis,
      );
      // A positive offset makes lyrics appear sooner.
      time -= offset;
      if (time.isNegative) time = Duration.zero;
      lines.add(LyricLine(time, text));
    }
  }
  if (lines.isEmpty) {
    final text = plain.join('\n').trim();
    return text.isEmpty
        ? const LyricsUnavailable('No lyrics found.')
        : PlainLyrics(text);
  }
  lines.sort((a, b) => a.time.compareTo(b.time));
  return TimedLyrics(lines);
}

/// Source of lyrics.
///
/// The Resonance API has no lyrics endpoint and the catalogue grants no
/// lyrics licence, so nothing is fetched or scraped. A licensed source can be
/// plugged in by overriding [lyricsSourceProvider].
abstract interface class LyricsSource {
  Future<Lyrics> lyricsFor(Song song);
}

class UnavailableLyricsSource implements LyricsSource {
  const UnavailableLyricsSource();

  @override
  Future<Lyrics> lyricsFor(Song song) async => const LyricsUnavailable(
    "Lyrics aren't available for this catalogue. The Resonance server "
    "doesn't provide a licensed lyrics source.",
  );
}

final lyricsSourceProvider = Provider<LyricsSource>(
  (ref) => const UnavailableLyricsSource(),
);

final lyricsProvider = FutureProvider.autoDispose.family<Lyrics, Song>(
  (ref, song) => ref.watch(lyricsSourceProvider).lyricsFor(song),
);
