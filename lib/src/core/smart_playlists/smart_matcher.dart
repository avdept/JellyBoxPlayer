import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/domain/models/models.dart';

class MatchContext {
  const MatchContext({
    required this.now,
    this.signals = const {},
    this.playlists = const {},
    this.albumRatings = const {},
    this.artistRatings = const {},
  });

  final DateTime now;
  final Map<String, SongSignal> signals;
  final Map<String, Set<String>> playlists;
  final Map<String, int> albumRatings;
  final Map<String, int> artistRatings;

  SongSignal signalOf(LibraryItem song) =>
      signals[song.id] ?? const SongSignal();
}

bool matchesNode(LibraryItem song, RuleNode node, MatchContext context) =>
    switch (node) {
      SmartRule() => matchesRule(song, node, context),
      RuleGroup(:final children) when children.isEmpty => true,
      RuleGroup(match: RuleMatch.all, :final children) => children.every(
        (child) => matchesNode(song, child, context),
      ),
      RuleGroup(match: RuleMatch.any, :final children) => children.any(
        (child) => matchesNode(song, child, context),
      ),
    };

bool matchesRule(LibraryItem song, SmartRule rule, MatchContext context) =>
    switch (rule.field) {
      SmartField.title => _matchText(rule, [song.name]),
      SmartField.artist => _matchRefs(rule, [
        for (final artist in song.effectiveArtists) (artist.id, artist.name),
      ]),
      SmartField.albumArtist => _matchRefs(rule, [
        for (final artist in song.albumArtists) (artist.id, artist.name),
        if (song.albumArtists.isEmpty && song.albumArtist != null)
          (null, song.albumArtist!),
      ]),
      SmartField.album => _matchRefs(rule, [
        if (song.albumName != null || song.albumId != null)
          (song.albumId, song.albumName ?? ''),
      ]),
      SmartField.genre => _matchRefs(rule, [
        for (final genre in song.genres) (null, genre),
      ]),
      SmartField.codec => _matchRefs(rule, [
        if (_codecOf(song) case final codec?) (codec, codec),
      ]),
      SmartField.playlist => _matchPlaylists(song, rule, context),
      SmartField.year => _matchNumber(rule, song.productionYear),
      SmartField.duration => _matchNumber(
        rule,
        song.duration > Duration.zero ? song.duration.inSeconds : null,
      ),
      SmartField.rating => _matchNumber(
        rule,
        song.userData.rating > 0 ? song.userData.rating : null,
      ),
      SmartField.albumRating => _matchNumber(
        rule,
        _positive(context.albumRatings[song.albumId]),
      ),
      SmartField.artistRating => _matchNumber(
        rule,
        artistRatingOf(song, context),
      ),
      SmartField.playCount => _matchNumber(rule, song.userData.playCount),
      SmartField.recentPlays => _matchNumber(
        rule,
        context.signalOf(song).playsIn(rule.period!),
      ),
      SmartField.favourite =>
        song.userData.isFavorite == (rule.operator == RuleOperator.isTrue),
      SmartField.lastPlayed => _matchLastPlayed(song, rule, context),
      SmartField.dateAdded => _matchDate(
        rule,
        song.dateAdded,
        known: song.dateAdded != null,
        now: context.now,
      ),
    };

DateTime? lastPlayedOf(LibraryItem song, MatchContext context) {
  final server = song.userData.lastPlayed;
  final local = context.signalOf(song).lastPlayed;
  if (server == null) return local;
  if (local == null) return server;
  return local.isAfter(server) ? local : server;
}

int? artistRatingOf(LibraryItem song, MatchContext context) {
  int? best;
  for (final artist in [...song.effectiveArtists, ...song.albumArtists]) {
    final rating = context.artistRatings[artist.id];
    if (rating != null && rating > 0 && (best == null || rating > best)) {
      best = rating;
    }
  }
  return best;
}

int? _positive(int? stars) => stars != null && stars > 0 ? stars : null;

String? _codecOf(LibraryItem song) {
  for (final source in song.audioSources) {
    final codec = source.codec ?? source.container;
    if (codec != null && codec.isNotEmpty) return codec.toLowerCase();
  }
  return null;
}

String _fold(String value) => value.trim().toLowerCase();

bool _matchText(SmartRule rule, List<String> values) {
  final text = _fold(rule.text ?? '');
  final folded = values.map(_fold);
  return switch (rule.operator) {
    RuleOperator.equals => folded.any((value) => value == text),
    RuleOperator.contains => folded.any((value) => value.contains(text)),
    RuleOperator.notContains => !folded.any((value) => value.contains(text)),
    _ => false,
  };
}

bool _matchRefs(SmartRule rule, List<(String?, String)> values) {
  bool matchesRef(RuleRef ref) => values.any(
    (value) =>
        (value.$1 != null && value.$1 == ref.id) ||
        _fold(value.$2) == _fold(ref.name),
  );

  return switch (rule.operator) {
    RuleOperator.isAnyOf => rule.refs.any(matchesRef),
    RuleOperator.isNoneOf => !rule.refs.any(matchesRef),
    RuleOperator.isEmpty => values.isEmpty,
    _ => _matchText(rule, [for (final value in values) value.$2]),
  };
}

bool _matchPlaylists(LibraryItem song, SmartRule rule, MatchContext context) {
  final inAny = rule.refs.any(
    (ref) => context.playlists[ref.id]?.contains(song.id) ?? false,
  );
  return rule.operator == RuleOperator.isAnyOf ? inAny : !inAny;
}

bool _matchNumber(SmartRule rule, num? value) => switch (rule.operator) {
  RuleOperator.isEmpty => value == null,
  RuleOperator.isNotEmpty => value != null,
  _ when value == null => false,
  RuleOperator.equals => value == rule.number,
  RuleOperator.greaterThan => value > rule.number!,
  RuleOperator.lessThan => value < rule.number!,
  RuleOperator.between => value >= rule.number! && value <= rule.upper!,
  _ => false,
};

bool _matchLastPlayed(LibraryItem song, SmartRule rule, MatchContext context) {
  final userData = song.userData;
  final everPlayed =
      userData.played ||
      userData.playCount > 0 ||
      lastPlayedOf(song, context) != null;
  return _matchDate(
    rule,
    lastPlayedOf(song, context),
    known: everPlayed,
    now: context.now,
  );
}

bool _matchDate(
  SmartRule rule,
  DateTime? value, {
  required bool known,
  required DateTime now,
}) => switch (rule.operator) {
  RuleOperator.isEmpty => !known,
  RuleOperator.isNotEmpty => known,
  RuleOperator.inLast =>
    value != null && !value.isBefore(rule.period!.startBefore(now)),
  RuleOperator.notInLast =>
    value == null || value.isBefore(rule.period!.startBefore(now)),
  _ => false,
};
