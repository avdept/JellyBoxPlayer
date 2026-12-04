import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';

class PlayHistorySignals implements SongSignals {
  PlayHistorySignals(this.history, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final PlayHistoryDatabase history;
  final DateTime Function() _now;

  @override
  Future<Map<String, SongSignal>> of(
    Iterable<String> songIds, {
    required Set<RulePeriod> windows,
  }) async {
    final now = _now();
    final lastPlays = await history.lastPlays();
    final counts = {
      for (final window in windows)
        window: await history.playCountsSince(window.startBefore(now)),
    };
    return {
      for (final id in songIds)
        if (lastPlays[id] case final lastPlayed?)
          id: SongSignal(
            lastPlayed: lastPlayed,
            plays: {
              for (final MapEntry(key: window, value: byId) in counts.entries)
                window: byId[id] ?? 0,
            },
          ),
    };
  }

  @override
  Future<List<String>> playedIn(
    RulePeriod window, {
    required int minPlays,
    required int limit,
  }) async {
    final counts = await history.playCountsSince(window.startBefore(_now()));
    final played =
        counts.entries.where((entry) => entry.value >= minPlays).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    return [for (final entry in played.take(limit)) entry.key];
  }
}
