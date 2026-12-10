import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

class CatalogPage {
  const CatalogPage({
    required this.songs,
    required this.scanned,
    this.truncated = false,
  });

  final List<LibraryItem> songs;
  final int scanned;
  final bool truncated;
}

// ignore: one_member_abstracts
abstract interface class SongCatalog {
  Stream<CatalogPage> candidates(
    SmartRules rules, {
    required int maxScanned,
  });
}

class SongSignal {
  const SongSignal({this.lastPlayed, this.plays = const {}});

  final DateTime? lastPlayed;
  final Map<RulePeriod, int> plays;

  int playsIn(RulePeriod window) => plays[window] ?? 0;
}

abstract interface class SongSignals {
  Future<Map<String, SongSignal>> of(
    Iterable<String> songIds, {
    required Set<RulePeriod> windows,
  });

  Future<List<String>> playedIn(
    RulePeriod window, {
    required int minPlays,
    required int limit,
  });
}

// ignore: one_member_abstracts
abstract interface class RatedItems {
  Future<Map<String, int>> rated();
}

// ignore: one_member_abstracts
abstract interface class PlaylistMembership {
  Future<List<LibraryItem>> songsOf(String playlistId);
}
