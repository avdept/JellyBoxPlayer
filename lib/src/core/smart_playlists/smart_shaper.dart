import 'dart:math';

import 'package:jplayer/src/core/smart_playlists/smart_matcher.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

List<LibraryItem> shapeSongs(
  Iterable<LibraryItem> songs,
  SmartRules rules, {
  required int seed,
  required MatchContext context,
}) {
  final ordered = _order(songs.toList(), rules.sort, seed, context);
  final perArtist = <String, int>{};
  final perAlbum = <String, int>{};
  final maxDuration = rules.maxMinutes == null
      ? null
      : Duration(minutes: rules.maxMinutes!);
  var total = Duration.zero;
  final result = <LibraryItem>[];
  for (final song in ordered) {
    if (rules.maxSongs case final max? when result.length >= max) break;
    if (maxDuration != null && total + song.duration > maxDuration) break;
    if (!_underCap(perArtist, _artistKey(song), rules.maxPerArtist)) continue;
    if (!_underCap(perAlbum, _albumKey(song), rules.maxPerAlbum)) continue;
    result.add(song);
    total += song.duration;
  }
  return result;
}

bool _underCap(Map<String, int> counts, String? key, int? cap) {
  if (cap == null || key == null) return true;
  final count = counts[key] ?? 0;
  if (count >= cap) return false;
  counts[key] = count + 1;
  return true;
}

String? _artistKey(LibraryItem song) {
  final artists = song.effectiveArtists;
  if (artists.isNotEmpty) return artists.first.id;
  final label = song.artistLabel.trim().toLowerCase();
  return label.isEmpty ? null : label;
}

String? _albumKey(LibraryItem song) =>
    song.albumId ?? song.albumName?.trim().toLowerCase();

List<LibraryItem> _order(
  List<LibraryItem> songs,
  SmartSort sort,
  int seed,
  MatchContext context,
) {
  songs.sort(_stable);
  if (sort.field == SmartSortField.random) {
    return songs..shuffle(Random(seed));
  }
  final window = sort.window ?? SmartRules.recentPlaysDefaultWindow;
  Comparable<dynamic>? keyOf(LibraryItem song) =>
      switch (sort.field) {
            SmartSortField.title => _text(song.name),
            SmartSortField.artist => _text(song.artistLabel),
            SmartSortField.album => _text(song.albumName),
            SmartSortField.year => song.productionYear,
            SmartSortField.duration => song.duration.inMilliseconds,
            SmartSortField.playCount => song.userData.playCount,
            SmartSortField.lastPlayed => lastPlayedOf(song, context),
            SmartSortField.dateAdded => song.dateAdded,
            SmartSortField.rating =>
              song.userData.rating > 0 ? song.userData.rating : null,
            SmartSortField.recentPlays =>
              context.signalOf(song).playsIn(window),
            SmartSortField.random => null,
          }
          as Comparable<dynamic>?;

  final keys = {for (final song in songs) song.id: keyOf(song)};
  final positions = {for (final (i, song) in songs.indexed) song.id: i};
  return songs..sort((a, b) {
    final left = keys[a.id];
    final right = keys[b.id];
    if (left == null || right == null) {
      if (left != null) return -1;
      if (right != null) return 1;
      return positions[a.id]!.compareTo(positions[b.id]!);
    }
    final byKey = sort.descending
        ? right.compareTo(left)
        : left.compareTo(right);
    return byKey != 0 ? byKey : positions[a.id]!.compareTo(positions[b.id]!);
  });
}

String? _text(String? value) {
  final folded = value?.trim().toLowerCase();
  return folded == null || folded.isEmpty ? null : folded;
}

int _stable(LibraryItem a, LibraryItem b) {
  final byArtist = a.artistLabel.toLowerCase().compareTo(
    b.artistLabel.toLowerCase(),
  );
  if (byArtist != 0) return byArtist;
  final byAlbum = (a.albumName ?? '').toLowerCase().compareTo(
    (b.albumName ?? '').toLowerCase(),
  );
  if (byAlbum != 0) return byAlbum;
  final byTrack = LibraryItem.compareAlbumOrder(a, b);
  if (byTrack != 0) return byTrack;
  return a.id.compareTo(b.id);
}
