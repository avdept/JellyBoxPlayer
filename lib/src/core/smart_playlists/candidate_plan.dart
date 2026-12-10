import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

class PlannerSupport {
  const PlannerSupport({
    this.songScanSorts = const {},
    this.songArtistFilter = false,
    this.songPlayedFilter = false,
  });

  final Set<ScanOrder> songScanSorts;
  final bool songArtistFilter;
  final bool songPlayedFilter;
}

enum ScanOrder { dateAdded, lastPlayed, playCount }

sealed class CandidateSource {
  const CandidateSource();

  int get cost;
}

class GenreSongs extends CandidateSource {
  const GenreSongs(this.genre);
  final RuleRef genre;
  @override
  int get cost => 6;
}

class ArtistSongs extends CandidateSource {
  const ArtistSongs(this.artist);
  final RuleRef artist;
  @override
  int get cost => 3;
}

class RatedSongs extends CandidateSource {
  const RatedSongs(this.set, {required this.minStars, this.maxStars});
  final RatedSet set;
  final int minStars;
  final int? maxStars;

  bool includes(int stars) =>
      stars >= minStars && (maxStars == null || stars <= maxStars!);

  @override
  int get cost => set == RatedSet.album ? 4 : 5;
}

class AlbumSongs extends CandidateSource {
  const AlbumSongs(this.album);
  final RuleRef album;
  @override
  int get cost => 1;
}

class PlaylistSongs extends CandidateSource {
  const PlaylistSongs(this.playlistId);
  final String playlistId;
  @override
  int get cost => 1;
}

class FavouriteSongs extends CandidateSource {
  const FavouriteSongs();
  @override
  int get cost => 4;
}

class LocallyPlayedSongs extends CandidateSource {
  const LocallyPlayedSongs(this.window, this.minPlays);
  final RulePeriod window;
  final int minPlays;
  @override
  int get cost => 2;
}

class ScannedSongs extends CandidateSource {
  const ScannedSongs(this.order, {this.since, this.minPlayCount});
  final ScanOrder order;
  final DateTime? since;
  final int? minPlayCount;
  @override
  int get cost => 7;
}

class PlayedSongs extends CandidateSource {
  const PlayedSongs({required this.played});
  final bool played;
  @override
  int get cost => played ? 8 : 9;
}

List<CandidateSource>? planCandidates(
  SmartRules rules,
  PlannerSupport support, {
  required DateTime now,
}) => _plan(rules.root, support, now);

List<CandidateSource>? _plan(
  RuleNode node,
  PlannerSupport support,
  DateTime now,
) {
  switch (node) {
    case SmartRule():
      return _planRule(node, support, now);
    case RuleGroup(:final children) when children.isEmpty:
      return null;
    case RuleGroup(match: RuleMatch.any, :final children):
      final union = <CandidateSource>[];
      for (final child in children) {
        final plan = _plan(child, support, now);
        if (plan == null) return null;
        union.addAll(plan);
      }
      return union;
    case RuleGroup(match: RuleMatch.all, :final children):
      List<CandidateSource>? cheapest;
      for (final child in children) {
        final plan = _plan(child, support, now);
        if (plan != null &&
            (cheapest == null || _cost(plan) < _cost(cheapest))) {
          cheapest = plan;
        }
      }
      return cheapest;
  }
}

int _cost(List<CandidateSource> sources) =>
    sources.fold(0, (sum, source) => sum + source.cost);

List<CandidateSource>? _planRule(
  SmartRule rule,
  PlannerSupport support,
  DateTime now,
) {
  final op = rule.operator;
  switch (rule.field) {
    case SmartField.genre when op == RuleOperator.isAnyOf:
      return [for (final ref in rule.refs) GenreSongs(ref)];
    case SmartField.artist
        when op == RuleOperator.isAnyOf && support.songArtistFilter:
    case SmartField.albumArtist when op == RuleOperator.isAnyOf:
      return [for (final ref in rule.refs) ArtistSongs(ref)];
    case SmartField.album when op == RuleOperator.isAnyOf:
      return [for (final ref in rule.refs) AlbumSongs(ref)];
    case SmartField.playlist when op == RuleOperator.isAnyOf:
      return [for (final ref in rule.refs) PlaylistSongs(ref.id)];
    case SmartField.favourite when op == RuleOperator.isTrue:
      return const [FavouriteSongs()];
    case SmartField.albumRating || SmartField.artistRating
        when op != RuleOperator.isEmpty && op != RuleOperator.lessThan:
      final minStars = op == RuleOperator.isNotEmpty ? 1 : _minimumOf(rule);
      if (minStars == null || minStars < 1) return null;
      return [
        RatedSongs(
          ratedSetOf(rule.field)!,
          minStars: minStars,
          maxStars: op == RuleOperator.isNotEmpty ? null : _maximumOf(rule),
        ),
      ];
    case SmartField.recentPlays:
      final minPlays = _minimumOf(rule);
      if (minPlays == null || minPlays < 1) return null;
      return [LocallyPlayedSongs(rule.period!, minPlays)];
    case SmartField.dateAdded when op == RuleOperator.inLast:
      if (!support.songScanSorts.contains(ScanOrder.dateAdded)) return null;
      return [
        ScannedSongs(
          ScanOrder.dateAdded,
          since: rule.period!.startBefore(now),
        ),
      ];
    case SmartField.lastPlayed when op == RuleOperator.inLast:
      final server = support.songScanSorts.contains(ScanOrder.lastPlayed)
          ? [
              ScannedSongs(
                ScanOrder.lastPlayed,
                since: rule.period!.startBefore(now),
              ),
            ]
          : _played(support, played: true);
      return server == null
          ? null
          : [...server, LocallyPlayedSongs(rule.period!, 1)];
    case SmartField.lastPlayed when op == RuleOperator.isNotEmpty:
      return _played(support, played: true);
    case SmartField.lastPlayed when op == RuleOperator.isEmpty:
      return _played(support, played: false);
    case SmartField.playCount:
      final minPlays = _minimumOf(rule);
      if (minPlays == null) return null;
      if (minPlays < 1) {
        final maxPlays = _maximumOf(rule);
        return maxPlays == 0 ? _played(support, played: false) : null;
      }
      if (support.songScanSorts.contains(ScanOrder.playCount)) {
        return [ScannedSongs(ScanOrder.playCount, minPlayCount: minPlays)];
      }
      return _played(support, played: true);
    case _:
      return null;
  }
}

List<CandidateSource>? _played(
  PlannerSupport support, {
  required bool played,
}) => support.songPlayedFilter ? [PlayedSongs(played: played)] : null;

int? _minimumOf(SmartRule rule) {
  final number = rule.number;
  if (number == null) return null;
  return switch (rule.operator) {
    RuleOperator.equals || RuleOperator.between => number.ceil(),
    RuleOperator.greaterThan => number.floor() + 1,
    RuleOperator.lessThan => 0,
    _ => null,
  };
}

int? _maximumOf(SmartRule rule) => switch (rule.operator) {
  RuleOperator.equals => rule.number?.floor(),
  RuleOperator.between => rule.upper?.floor(),
  RuleOperator.lessThan when rule.number != null => rule.number!.ceil() - 1,
  _ => null,
};
