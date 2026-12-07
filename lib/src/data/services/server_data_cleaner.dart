import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/data/storages/cast_session_storage.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/data/storages/generated_playlist_database.dart';
import 'package:jplayer/src/data/storages/instant_mix_database.dart';
import 'package:jplayer/src/data/storages/pins_database.dart';
import 'package:jplayer/src/data/storages/play_history_database.dart';
import 'package:jplayer/src/data/storages/playback_storage.dart';
import 'package:jplayer/src/data/storages/playlist_cover_database.dart';
import 'package:jplayer/src/data/storages/playlist_cover_files.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/data/storages/resume_point_database.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';

class ServerDataCleaner {
  ServerDataCleaner(
    String serverId, {
    required String userId,
    DownloadDatabase? database,
    PlaylistCoverFiles? coverFiles,
  }) : _database =
           database ?? DownloadDatabase(serverId: serverId, userId: userId),
       _coverFiles = coverFiles ?? PlaylistCoverFiles();

  final DownloadDatabase _database;
  final PlaylistCoverFiles _coverFiles;

  bool get _scoped => _database.serverId.isNotEmpty;

  String get _serverId => _database.serverId;

  String get _userId => _database.userId;

  Future<DownloadSummary> downloads({required bool wholeServer}) async {
    if (!_scoped) return (songs: 0, bytes: 0);
    return _database.removableDownloads(wholeServer: wholeServer);
  }

  Future<void> deleteUser({bool generatedPlaylists = true}) async {
    if (!_scoped || _userId.isEmpty) return;
    await DownloadPaths.init();
    for (final directory in await _database.deleteForUser()) {
      await DownloadPaths.deleteAlbumDirectory(directory);
    }
    final userId = _userId;
    await InstantMixDatabase(_database, userId: userId).deleteForUser();
    await PlayHistoryDatabase(_database, userId: userId).deleteForUser();
    await PinsDatabase(_database, userId: userId).deleteForUser();
    await ResumePointDatabase(_database, userId: userId).deleteForUser();
    await SmartPlaylistDatabase(_database, userId: userId).deleteForUser();
    final covers = PlaylistCoverDatabase(_database, userId: userId);
    for (final cover in await covers.all()) {
      try {
        await _coverFiles.deleteOthers(
          serverId: _serverId,
          userId: userId,
          playlistId: cover.playlistId,
        );
      } on Object {
        continue;
      }
    }
    await covers.deleteForUser();
    if (generatedPlaylists) {
      await GeneratedPlaylistDatabase(_database).deleteForUser(userId);
    }
    await PlaybackStorage().clear(_serverId, userId);
    await CastSessionStorage().clear(_serverId, userId);
  }

  Future<void> deleteServer() async {
    if (!_scoped) return;
    await DownloadPaths.init();
    for (final directory in await _database.deleteServerDownloads()) {
      await DownloadPaths.deleteAlbumDirectory(directory);
    }
    await QueueCacheDatabase(_database).deleteAll();
    await InstantMixDatabase(_database).deleteAll();
    await PlayHistoryDatabase(_database).deleteAll();
    await PinsDatabase(_database).deleteAll();
    await ResumePointDatabase(_database).deleteAll();
    await PlaylistCoverDatabase(_database).deleteAll();
    await SmartPlaylistDatabase(_database).deleteAll();
    await PlaybackStorage().clearLegacy(_serverId);
    await CastSessionStorage().clearLegacy(_serverId);
    try {
      await _coverFiles.deleteServer(_serverId);
    } on Object {
      return;
    }
  }
}

final ProviderFamily<ServerDataCleaner, AccountKey> serverDataCleanerProvider =
    Provider.family<ServerDataCleaner, AccountKey>(
      (ref, key) => ServerDataCleaner(key.serverId, userId: key.userId),
    );
