import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/core/smart_playlists/song_catalog.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';

typedef SmartEvaluatorFactory =
    SmartEvaluator Function(PlaylistMembership playlists, String? libraryId);

class SmartPlaylistRefresher {
  SmartPlaylistRefresher({
    required Future<SmartPlaylist?> Function(String id) definition,
    required SmartPlaylistDatabase database,
    required SmartEvaluatorFactory evaluator,
    required Future<List<LibraryItem>> Function(String id) otherPlaylistSongs,
    required String? Function() libraryId,
    required bool Function() isOffline,
    DateTime Function()? now,
    Random? random,
  }) : _definition = definition,
       _database = database,
       _evaluator = evaluator,
       _otherPlaylistSongs = otherPlaylistSongs,
       _libraryId = libraryId,
       _isOffline = isOffline,
       _now = now ?? DateTime.now,
       _random = random ?? Random();

  final Future<SmartPlaylist?> Function(String id) _definition;
  final SmartPlaylistDatabase _database;
  final SmartEvaluatorFactory _evaluator;
  final Future<List<LibraryItem>> Function(String id) _otherPlaylistSongs;
  final String? Function() _libraryId;
  final bool Function() _isOffline;
  final DateTime Function() _now;
  final Random _random;
  final _inFlight = <String, Future<SmartSnapshot?>>{};

  Future<SmartSnapshot?> contents(String playlistId, {bool force = false}) {
    final running = _inFlight[playlistId];
    if (running != null) return running;
    final future = _contents(playlistId, force: force, chain: {playlistId});
    _inFlight[playlistId] = future;
    return future.whenComplete(() => _inFlight.remove(playlistId));
  }

  Future<SmartResult> preview(
    SmartRules rules, {
    String? playlistId,
    void Function(SmartProgress progress)? onProgress,
  }) => _evaluator(
    _Membership(this, {?playlistId}),
    _libraryId(),
  ).evaluate(rules, seed: 0, onProgress: onProgress);

  Future<SmartSnapshot?> _contents(
    String playlistId, {
    required bool force,
    required Set<String> chain,
  }) async {
    final playlist = await _definition(playlistId);
    if (playlist == null) return null;
    final stored = await _database.snapshot(playlistId);
    final libraryId = _libraryId();
    if (!force &&
        stored != null &&
        stored.isCurrentFor(playlist, libraryId: libraryId, now: _now())) {
      return stored;
    }
    if (_isOffline()) return stored;
    try {
      return await _evaluate(playlist, libraryId, chain);
    } on Object catch (error) {
      if (force || stored == null) rethrow;
      debugPrint('[SmartPlaylists] "${playlist.name}" refresh failed: $error');
      return stored;
    }
  }

  Future<SmartSnapshot> _evaluate(
    SmartPlaylist playlist,
    String? libraryId,
    Set<String> chain,
  ) async {
    final seed = _random.nextInt(1 << 31);
    final result = await _evaluator(
      _Membership(this, chain),
      libraryId,
    ).evaluate(playlist.rules, seed: seed);
    final snapshot = SmartSnapshot(
      playlistId: playlist.id,
      songs: result.songs,
      seed: seed,
      refreshedAt: result.evaluatedAt,
      definedAt: playlist.updatedAt,
      libraryId: libraryId,
      matched: result.matched,
      truncated: result.truncated,
    );
    await _database.saveSnapshot(snapshot);
    return snapshot;
  }
}

class _Membership implements PlaylistMembership {
  _Membership(this._refresher, this._chain);

  final SmartPlaylistRefresher _refresher;
  final Set<String> _chain;
  final _cache = <String, Future<List<LibraryItem>>>{};

  @override
  Future<List<LibraryItem>> songsOf(String playlistId) =>
      _cache.putIfAbsent(playlistId, () async {
        if (!EphemeralPlaylistId.isSmart(playlistId)) {
          return _refresher._otherPlaylistSongs(playlistId);
        }
        if (_chain.contains(playlistId)) return const [];
        final snapshot = await _refresher._contents(
          playlistId,
          force: false,
          chain: {..._chain, playlistId},
        );
        return snapshot?.songs ?? const [];
      });
}
