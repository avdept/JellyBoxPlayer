import 'package:flutter/foundation.dart';
import 'package:jplayer/src/domain/models/models.dart';

class SmartPlaylistPrefetch {
  SmartPlaylistPrefetch({
    required Future<List<SmartPlaylist>> Function() playlists,
    required Future<void> Function(String id) refresh,
    required bool Function() canRun,
  }) : _playlists = playlists,
       _refresh = refresh,
       _canRun = canRun;

  final Future<List<SmartPlaylist>> Function() _playlists;
  final Future<void> Function(String id) _refresh;
  final bool Function() _canRun;
  var _running = false;
  var _again = false;

  Future<void> run() async {
    if (_running) {
      _again = true;
      return;
    }
    _running = true;
    try {
      do {
        _again = false;
        if (!_canRun()) return;
        for (final playlist in await _playlists()) {
          if (!_prefetched(playlist.refresh)) continue;
          if (!_canRun()) return;
          try {
            await _refresh(playlist.id);
          } on Object catch (error) {
            debugPrint(
              '[SmartPlaylists] prefetch of "${playlist.name}" failed: $error',
            );
          }
        }
      } while (_again);
    } finally {
      _running = false;
    }
  }

  static bool _prefetched(SmartRefresh refresh) => switch (refresh) {
    SmartRefresh.daily || SmartRefresh.weekly => true,
    SmartRefresh.live || SmartRefresh.manual => false,
  };
}
