import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_painter.dart';
import 'package:jplayer/src/data/providers/playlist_cover_database_provider.dart';
import 'package:jplayer/src/data/storages/playlist_cover_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/domain/models/models.dart';

typedef PlaylistCover = ({PlaylistCoverDesign design, File file});

typedef PlaylistCoverRenderer =
    Future<Uint8List> Function(PlaylistCoverDesign design);

class PlaylistCoversNotifier extends StateNotifier<Map<String, PlaylistCover>> {
  PlaylistCoversNotifier(
    this._database,
    this._files, {
    PlaylistCoverRenderer? render,
    DateTime Function()? now,
  }) : _render = render ?? renderPlaylistCover,
       _now = now ?? DateTime.now,
       super(const {}) {
    restored = _restore();
  }

  final PlaylistCoverDatabase _database;
  final PlaylistCoverFiles _files;
  final PlaylistCoverRenderer _render;
  final DateTime Function() _now;

  late final Future<void> restored;

  static bool canCustomize(String playlistId) =>
      UserPlaylist.of(playlistId) == null;

  PlaylistCoverDesign? designOf(String playlistId) => state[playlistId]?.design;

  Future<void> _restore() async {
    final loaded = await _load();
    if (mounted && loaded != null && loaded.isNotEmpty) {
      state = {...loaded, ...state};
    }
  }

  Future<void> reload() async {
    final userId = _database.userId;
    final loaded = await _load();
    if (!mounted || userId == null || loaded == null) return;
    final previous = state;
    state = loaded;
    for (final playlistId in {...previous.keys, ...loaded.keys}) {
      final kept = loaded[playlistId]?.file;
      if (kept?.path == previous[playlistId]?.file.path) continue;
      await _files.deleteOthers(
        serverId: _database.serverId,
        userId: userId,
        playlistId: playlistId,
        keep: kept,
      );
    }
  }

  Future<Map<String, PlaylistCover>?> _load() async {
    final userId = _database.userId;
    if (userId == null) return null;
    final List<StoredPlaylistCover> stored;
    try {
      stored = await _database.all();
    } on Object {
      return null;
    }
    final loaded = <String, PlaylistCover>{};
    for (final cover in stored) {
      if (!canCustomize(cover.playlistId)) continue;
      try {
        final file = await _fileFor(userId, cover.playlistId, cover.updatedAt);
        if (!file.existsSync()) {
          await _files.write(file, await _render(cover.design));
        }
        loaded[cover.playlistId] = (design: cover.design, file: file);
      } on Object {
        continue;
      }
    }
    return loaded;
  }

  Future<void> save(String playlistId, PlaylistCoverDesign design) async {
    final userId = _database.userId;
    if (userId == null) throw StateError('no signed-in user');
    if (!canCustomize(playlistId)) {
      throw StateError('$playlistId keeps its own cover');
    }
    final updatedAt = _now();
    final file = await _fileFor(userId, playlistId, updatedAt);
    await _files.write(file, await _render(design));
    await _database.save((
      playlistId: playlistId,
      design: design,
      updatedAt: updatedAt,
    ));
    if (mounted) {
      state = {...state, playlistId: (design: design, file: file)};
    }
    await _files.deleteOthers(
      serverId: _database.serverId,
      userId: userId,
      playlistId: playlistId,
      keep: file,
    );
  }

  Future<void> remove(String playlistId) async {
    final userId = _database.userId;
    if (userId == null) return;
    if (mounted && state.containsKey(playlistId)) {
      state = {...state}..remove(playlistId);
    }
    await _database.delete(playlistId);
    await _files.deleteOthers(
      serverId: _database.serverId,
      userId: userId,
      playlistId: playlistId,
    );
  }

  Future<File> _fileFor(
    String userId,
    String playlistId,
    DateTime updatedAt,
  ) => _files.fileFor(
    serverId: _database.serverId,
    userId: userId,
    playlistId: playlistId,
    updatedAt: updatedAt,
  );
}

final ProviderFamily<File?, String> customPlaylistCoverProvider =
    Provider.family<File?, String>(
      (ref, playlistId) => ref.watch(
        playlistCoversProvider.select((covers) => covers[playlistId]?.file),
      ),
    );

final playlistCoverFilesProvider = Provider<PlaylistCoverFiles>(
  (ref) => PlaylistCoverFiles(),
);

final playlistCoversProvider =
    StateNotifierProvider<PlaylistCoversNotifier, Map<String, PlaylistCover>>(
      (ref) => PlaylistCoversNotifier(
        ref.watch(playlistCoverDatabaseProvider),
        ref.watch(playlistCoverFilesProvider),
      ),
    );
