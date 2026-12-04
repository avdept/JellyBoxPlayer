import 'dart:math';

import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/ephemeral_playlist/ephemeral_playlist_id.dart';
import 'package:jplayer/src/domain/models/library_item/item_kind.dart';
import 'package:jplayer/src/domain/models/library_item/library_item.dart';

enum SmartRefresh { live, daily, weekly, manual }

class SmartPlaylist {
  const SmartPlaylist({
    required this.id,
    required this.name,
    required this.rules,
    required this.createdAt,
    required this.updatedAt,
    this.refresh = SmartRefresh.daily,
  });

  final String id;
  final String name;
  final SmartRules rules;
  final SmartRefresh refresh;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get downloadable => refresh != SmartRefresh.live;

  static String newId() {
    final source = Random.secure();
    final hex = [
      for (var i = 0; i < 16; i++)
        source.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    return EphemeralPlaylistId.smart(hex);
  }

  LibraryItem get item => LibraryItem(
    id: id,
    name: name,
    kind: ItemKind.playlist,
    readOnly: true,
  );

  SmartPlaylist copyWith({
    String? name,
    SmartRules? rules,
    SmartRefresh? refresh,
    DateTime? updatedAt,
  }) => SmartPlaylist(
    id: id,
    name: name ?? this.name,
    rules: rules ?? this.rules,
    refresh: refresh ?? this.refresh,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}

class SmartSnapshot {
  const SmartSnapshot({
    required this.playlistId,
    required this.songs,
    required this.seed,
    required this.refreshedAt,
    required this.definedAt,
    this.libraryId,
    this.matched = 0,
    this.truncated = false,
  });

  static const liveGrace = Duration(minutes: 1);

  final String playlistId;
  final List<LibraryItem> songs;
  final int seed;
  final DateTime refreshedAt;
  final DateTime definedAt;
  final String? libraryId;
  final int matched;
  final bool truncated;

  bool isCurrentFor(
    SmartPlaylist playlist, {
    required String? libraryId,
    required DateTime now,
  }) {
    if (definedAt.millisecondsSinceEpoch !=
        playlist.updatedAt.millisecondsSinceEpoch) {
      return false;
    }
    if (this.libraryId != libraryId) return false;
    final age = now.difference(refreshedAt);
    if (age.isNegative) return true;
    return switch (playlist.refresh) {
      SmartRefresh.live => age < liveGrace,
      SmartRefresh.daily => _sameLocalDay(refreshedAt, now),
      SmartRefresh.weekly => age < const Duration(days: 7),
      SmartRefresh.manual => true,
    };
  }

  static bool _sameLocalDay(DateTime a, DateTime b) {
    final left = a.toLocal();
    final right = b.toLocal();
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

bool smartPlaylistsCycle(
  String playlistId,
  SmartRules rules,
  Map<String, SmartRules> others,
) {
  final visited = <String>{};
  final pending = [...rules.playlistIds];
  while (pending.isNotEmpty) {
    final next = pending.removeLast();
    if (next == playlistId) return true;
    if (!visited.add(next)) continue;
    pending.addAll(others[next]?.playlistIds ?? const {});
  }
  return false;
}
