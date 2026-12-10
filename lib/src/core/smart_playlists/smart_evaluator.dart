import 'package:jplayer/src/core/smart_playlists/smart_matcher.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/smart_shaper.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/domain/models/models.dart';

class InvalidSmartRules implements Exception {
  const InvalidSmartRules();

  @override
  String toString() => 'InvalidSmartRules';
}

class SmartResult {
  const SmartResult({
    required this.songs,
    required this.matched,
    required this.scanned,
    required this.truncated,
    required this.evaluatedAt,
  });

  final List<LibraryItem> songs;
  final int matched;
  final int scanned;
  final bool truncated;
  final DateTime evaluatedAt;
}

class SmartEvaluator {
  SmartEvaluator({
    required this.catalog,
    required this.signals,
    required this.playlists,
    this.ratings = const {},
    this.maxScanned = 30000,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final SongCatalog catalog;
  final SongSignals signals;
  final PlaylistMembership playlists;
  final Map<RatedSet, RatedItems> ratings;
  final int maxScanned;
  final DateTime Function() _now;

  Future<SmartResult> evaluate(
    SmartRules rules, {
    required int seed,
    void Function(int scanned)? onProgress,
  }) async {
    if (!rules.isValid) throw const InvalidSmartRules();
    final now = _now().toUtc();

    final candidates = <String, LibraryItem>{};
    var scanned = 0;
    var truncated = false;
    await for (final page in catalog.candidates(
      rules,
      maxScanned: maxScanned,
    )) {
      for (final song in page.songs) {
        if (song.kind == ItemKind.song && !song.isRadioStream) {
          candidates.putIfAbsent(song.id, () => song);
        }
      }
      scanned = page.scanned;
      truncated = truncated || page.truncated;
      onProgress?.call(scanned);
    }

    final context = MatchContext(
      now: now,
      signals: await signals.of(candidates.keys, windows: rules.playWindows),
      playlists: await _memberships(rules.playlistIds),
      albumRatings: await _rated(rules, RatedSet.album),
      artistRatings: await _rated(rules, RatedSet.artist),
    );
    final matched = [
      for (final song in candidates.values)
        if (matchesNode(song, rules.root, context)) song,
    ];
    return SmartResult(
      songs: shapeSongs(matched, rules, seed: seed, context: context),
      matched: matched.length,
      scanned: scanned,
      truncated: truncated,
      evaluatedAt: now,
    );
  }

  Future<Map<String, int>> _rated(SmartRules rules, RatedSet set) async {
    if (!rules.ratedSets.contains(set)) return const {};
    return await ratings[set]?.rated() ?? const {};
  }

  Future<Map<String, Set<String>>> _memberships(Set<String> ids) async {
    final entries = await Future.wait([
      for (final id in ids)
        playlists
            .songsOf(id)
            .then((songs) => MapEntry(id, {for (final song in songs) song.id})),
    ]);
    return Map.fromEntries(entries);
  }
}
