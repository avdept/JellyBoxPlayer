import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:jplayer/main.dart' as app show deviceId;
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/profile_secrets.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:jplayer/src/domain/playback/playback_target_provider.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/pins_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/sync_hydrator_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/animated_cover_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/system_volume_provider.dart';
import 'package:jplayer/src/domain/providers/volume_provider.dart';
import 'package:jplayer/src/domain/sync/sync_hydrator.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';
import 'package:just_audio/just_audio.dart';

String continuityDeviceName() {
  if (kIsWeb) return 'Browser';
  if (Platform.isMacOS) return 'Mac';
  if (Platform.isIOS) return 'iPhone';
  if (Platform.isAndroid) return TvMode.isTv ? 'Android TV' : 'Android phone';
  if (Platform.isWindows) return 'Windows PC';
  if (Platform.isLinux) return 'Linux desktop';
  return 'JellyBox';
}

String continuityPlatformName() {
  if (kIsWeb) return 'web';
  if (Platform.isAndroid && TvMode.isTv) return 'androidtv';
  return Platform.operatingSystem;
}

class CloudHostAdapter implements CloudHost<LibraryItem> {
  CloudHostAdapter(this._ref) {
    _ref.listen(playbackProvider, (_, next) => _playback.add(_snapshot(next)));
    _loopMode = _ref
        .read(playerProvider)
        .loopModeStream
        .distinct()
        .skip(1)
        .listen((_) {
          if (_ref.exists(playbackProvider)) _playback.add(playback);
        });
    if (_ref.read(usesSystemVolumeProvider)) {
      _ref.listen(systemVolumeProvider, (_, _) {
        if (_systemScope && _ref.exists(playbackProvider)) {
          _playback.add(playback);
        }
      });
    }
  }

  bool get _systemScope =>
      _ref.read(usesSystemVolumeProvider) &&
      _ref.read(playbackTargetProvider).kind == PlaybackTargetKind.local;

  final Ref _ref;

  final _playback = StreamController<CloudPlayback?>.broadcast();
  late final StreamSubscription<LoopMode> _loopMode;
  ProviderSubscription<VolumeState>? _volume;

  @override
  String get deviceId => app.deviceId;

  @override
  String get deviceName => _ref.read(deviceNameProvider);

  @override
  String get platform => continuityPlatformName();

  @override
  String? get backendRef => _ref.read(currentServerIdProvider);

  @override
  String? get benchUserId {
    final user = _ref.read(currentUserProvider);
    final serverId = _ref.read(currentServerIdProvider);
    if (user == null || serverId == null) return null;
    return '$serverId:${user.userId}';
  }

  @override
  CloudPlayback? get playback => _snapshot(_ref.read(playbackProvider));

  @override
  Stream<CloudPlayback?> get playbackChanges => _playback.stream;

  @override
  Future<List<LibraryItem>> itemsByIds(List<String> ids) =>
      _ref.read(mediaServerClientProvider).getItemsByIds(ids);

  @override
  Future<LibraryItem?> albumById(String id) async {
    try {
      return await _ref
          .read(mediaServerClientProvider)
          .getItem(id, kind: ItemKind.album);
    } on Object {
      return null;
    }
  }

  @override
  LibraryItem placeholderAlbumFor(LibraryItem song) => LibraryItem(
    id: song.albumId ?? song.id,
    name: song.albumName ?? song.name,
    kind: ItemKind.album,
  );

  @override
  Future<void> play({
    required List<LibraryItem> songs,
    required int index,
    required LibraryItem? album,
    required String? sourceId,
    required Duration position,
    required bool autoPlay,
    required bool shuffle,
  }) async {
    _ref.read(playbackArrivedProvider.notifier).state++;
    final playback = _ref.read(playbackProvider.notifier);
    await playback.play(
      songs[index],
      songs,
      album ?? placeholderAlbumFor(songs[index]),
      sourceId: sourceId,
      initialPosition: position,
      autoPlay: autoPlay,
      reshuffle: false,
    );
    playback.adoptShuffle(enabled: shuffle);
  }

  @override
  Future<void> playQueue({
    required List<LibraryItem> songs,
    required int index,
    required LibraryItem? album,
    required String? sourceId,
    required Duration position,
  }) {
    _ref.read(playbackArrivedProvider.notifier).state++;
    return _ref
        .read(playbackProvider.notifier)
        .play(
          songs[index],
          songs,
          album ?? placeholderAlbumFor(songs[index]),
          sourceId: sourceId,
          initialPosition: position > Duration.zero ? position : null,
        );
  }

  @override
  Future<bool> enqueue({
    required List<LibraryItem> songs,
    required bool playNext,
  }) {
    final playback = _ref.read(playbackProvider.notifier);
    return playNext
        ? playback.playNextAll(songs)
        : playback.addAllToQueue(songs);
  }

  @override
  Future<bool> replaceUpcoming({
    required List<LibraryItem> songs,
    required LibraryItem? album,
    required String? sourceId,
  }) => _ref
      .read(playbackProvider.notifier)
      .replaceUpcoming(
        songs,
        album ?? placeholderAlbumFor(songs.first),
        sourceId: sourceId,
      );

  @override
  Future<void> moveInQueue(int from, int to) =>
      _ref.read(playbackProvider.notifier).moveInQueue(from, to);

  @override
  Future<void> removeFromQueue(int index) =>
      _ref.read(playbackProvider.notifier).removeFromQueue(index);

  @override
  Future<void> pause() => _ref.read(playbackProvider.notifier).pause();

  @override
  Future<void> resume() => _ref.read(playbackProvider.notifier).resume();

  @override
  Future<void> skipNext() => _ref.read(playbackProvider.notifier).next();

  @override
  Future<void> skipPrevious() => _ref.read(playbackProvider.notifier).prev();

  @override
  Future<void> seek(Duration position) =>
      _ref.read(playbackProvider.notifier).seek(position);

  @override
  Future<void> setShuffle({required bool enabled}) =>
      _ref.read(playbackProvider.notifier).setShuffle(enabled: enabled);

  @override
  Future<void> setRepeat(String mode) =>
      _ref.read(playerProvider).setLoopMode(switch (mode) {
        'all' => LoopMode.all,
        'one' => LoopMode.one,
        _ => LoopMode.off,
      });

  @override
  Future<void> setVolume(double level) async {
    if (_systemScope) {
      return _ref.read(systemVolumeProvider.notifier).setLevel(level);
    }
    await _ref.read(volumeProvider.notifier).setLevel(level);
    _watchVolume();
  }

  @override
  Future<void> skipTo(int index) =>
      _ref.read(playbackProvider.notifier).skipTo(index, autoPlay: true);

  @override
  Future<void> releaseOutput() async {
    final playback = _ref.read(playbackProvider.notifier);
    if (playback.target.kind == PlaybackTargetKind.local) return;
    await playback.switchTarget(_ref.read(localPlaybackTargetProvider));
  }

  @override
  bool get rendersLocally =>
      _ref.read(playbackProvider.notifier).target.kind ==
      PlaybackTargetKind.local;

  @override
  Duration get bufferedPosition => _ref.read(playerProvider).bufferedPosition;

  @override
  Future<int?> millisUntilPlaying() {
    final clock = Stopwatch()..start();
    return _ref
        .read(playerProvider)
        .playerStateStream
        .firstWhere(
          (state) =>
              state.playing && state.processingState == ProcessingState.ready,
        )
        .then<int?>((_) => clock.elapsedMilliseconds)
        .timeout(const Duration(seconds: 4), onTimeout: () => null);
  }

  @override
  Future<String?> readSecret(String key) =>
      _ref.read(secureStorageProvider).read(key: _profileKey(key));

  @override
  Future<void> writeSecret(String key, String value) => _ref
      .read(secureStorageProvider)
      .write(key: _profileKey(key), value: value);

  @override
  Future<void> deleteSecret(String key) =>
      _ref.read(secureStorageProvider).delete(key: _profileKey(key));

  String _profileKey(String key) =>
      ProfileSecrets.key(key, _ref.read(activeProfileIdProvider));

  @override
  Future<Object> get store => _ref.read(downloadDatabaseProvider).database;

  @override
  Map<String, Object?> get context {
    final settings = _ref.read(appSettingsProvider.notifier);
    return {
      'server': _ref.read(currentServerIdProvider),
      'user': _ref.read(currentUserProvider)?.userId,
      'settings': settings.syncedValues,
      'stamps': settings.syncStamps,
      'sync':
          settings.isEnabled(AppSetting.linkSync) &&
          !_ref.read(isOfflineProvider),
    };
  }

  @override
  Future<void> apply(Map<String, Object?> change) async {
    switch (change['k']) {
      case 'settings':
        _ref.read(appSettingsProvider.notifier).applyRemote(
          _stringKeyed(change['values']),
          {
            for (final entry in _stringKeyed(change['stamps']).entries)
              if (entry.value case final num stamp) entry.key: stamp.toInt(),
          },
        );
      case 'resume_points':
        await _hydrate((hydrator) => hydrator.hydrateResumePoints());
        _ref.read(resumePointsChangedProvider.notifier).state++;
      case 'play_history':
        _ref.read(playHistoryChangedProvider.notifier).state++;
      case 'pins':
        await _hydrate((hydrator) => hydrator.hydratePins());
        await _ref.read(pinsProvider.notifier).reload();
      case 'playlist_covers':
        await _ref.read(playlistCoversProvider.notifier).reload();
      case 'hidden_animated_covers':
        await _ref.read(hiddenAnimatedCoversProvider.notifier).reload();
      case 'smart_playlists':
        await _ref.read(smartPlaylistsProvider.notifier).applyRemote();
      case 'instant_mixes':
        await _hydrate((hydrator) => hydrator.hydrateInstantMixes());
        await _ref.read(instantMixesProvider.notifier).reload();
      case 'generated_playlists':
        await _hydrate((hydrator) => hydrator.hydrateGeneratedPlaylists());
        _ref.invalidate(todaysPlaylistsProvider);
        _ref.invalidate(todaysPlaylistSongsProvider);
      case 'generated_playlist_items':
        await _hydrate((hydrator) => hydrator.hydrateGeneratedPlaylists());
        _ref.invalidate(todaysPlaylistSongsProvider);
    }
  }

  Future<void> _hydrate(Future<bool> Function(SyncHydrator) run) async {
    try {
      await run(_ref.read(syncHydratorProvider));
    } on Object catch (error, stackTrace) {
      cloudError('sync.hydrate', error, stackTrace, const {});
    }
  }

  static Map<String, Object?> _stringKeyed(Object? raw) => raw is Map
      ? {
          for (final entry in raw.entries)
            if (entry.key case final String key) key: entry.value,
        }
      : const {};

  void dispose() {
    _volume?.close();
    unawaited(_loopMode.cancel());
    unawaited(_playback.close());
  }

  void _watchVolume() {
    if (_volume != null || !_ref.exists(volumeProvider)) return;
    _volume = _ref.listen(volumeProvider, (_, _) => _playback.add(playback));
  }

  double get _volumeLevel => _systemScope
      ? _ref.read(systemVolumeProvider)
      : _ref.exists(volumeProvider)
      ? _ref.read(volumeProvider).effectiveLevel
      : _ref
            .read(appSettingsProvider.notifier)
            .numberOf(AppSetting.playerVolume)
            .clamp(0.0, 1.0);

  CloudPlayback? _snapshot(PlaybackState playback) {
    _watchVolume();
    if (playback.songs.isEmpty) return null;
    return CloudPlayback(
      itemIds: [for (final song in playback.songs) song.id],
      albumId: playback.album?.id,
      sourceId: playback.sourceId,
      index: playback.currentMediaIndex ?? 0,
      position: playback.position,
      playing: playback.status.isPlaying,
      shuffle: playback.shuffleEnabled,
      repeat: _ref.read(playerProvider).loopMode.name,
      volume: _volumeLevel,
    );
  }
}
