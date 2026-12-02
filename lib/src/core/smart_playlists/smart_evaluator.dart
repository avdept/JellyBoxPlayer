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

class SmartProgress {
  const SmartProgress({required this.scanned, required this.candidates});

  final int scanned;
  final int candidates;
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
    this.budget = const CatalogBudget(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final SongCatalog catalog;
  final SongSignals signals;
  final PlaylistMembership playlists;
  final CatalogBudget budget;
  final DateTime Function() _now;

  Future<SmartResult> evaluate(
    SmartRules rules, {
    required int seed,
    void Function(SmartProgress progress)? onProgress,
  }) async {
    if (!rules.isValid) throw const InvalidSmartRules();
    final now = _now().toUtc();

    final candidates = <String, LibraryItem>{};
    var scanned = 0;
    var truncated = false;
    await for (final page in catalog.candidates(rules, budget: budget)) {
      for (final song in page.songs) {
        if (song.kind == ItemKind.song && !song.isRadioStream) {
          candidates.putIfAbsent(song.id, () => song);
        }
      }
      scanned = page.scanned;
      truncated = truncated || page.truncated;
      onProgress?.call(
        SmartProgress(scanned: scanned, candidates: candidates.length),
      );
    }

    final context = MatchContext(
      now: now,
      signals: await signals.of(candidates.keys, windows: rules.playWindows),
      playlists: await _memberships(rules.playlistIds),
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
