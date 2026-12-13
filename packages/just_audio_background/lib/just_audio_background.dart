import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:rxdart/rxdart.dart';
import 'package:synchronized/synchronized.dart';

export 'package:audio_service/audio_service.dart'
    show AudioServiceShuffleMode, MediaControl, MediaItem;

late _BrowsingSwitchAudioHandler _audioHandler;
late JustAudioPlatform _platform;

abstract class AudioBrowseDelegate {
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]);

  Future<MediaItem?> getMediaItem(String mediaId);

  Future<List<MediaItem>> search(String query, [Map<String, dynamic>? extras]);

  Future<void> playFromMediaId(String mediaId, [Map<String, dynamic>? extras]);

  Future<void> playFromSearch(String query, [Map<String, dynamic>? extras]);

  Stream<String?> get childrenChanged;
}

/// Provides the [init] method to initialise just_audio for background playback.
class JustAudioBackground {
  /// Initialise just_audio for background playback. This should be called from
  /// your app's `main` method. e.g.:
  ///
  /// ```dart
  /// Future<void> main() async {
  ///   await JustAudioBackground.init(
  ///     androidNotificationChannelId: 'com.ryanheise.bg_demo.channel.audio',
  ///     androidNotificationChannelName: 'Audio playback',
  ///     androidNotificationOngoing: true,
  ///   );
  ///   runApp(MyApp());
  /// }
  /// ```
  ///
  /// Each parameter controls a behaviour in audio_service. Consult
  /// audio_service's `AudioServiceConfig` API documentation for more
  /// information.
  static const _pendingPlayWindow = Duration(minutes: 1);
  static DateTime? _pendingPlayAt;

  static void rememberPlay() => _pendingPlayAt = DateTime.now();

  static bool takePendingPlay() {
    final at = _pendingPlayAt;
    _pendingPlayAt = null;
    return at != null && DateTime.now().difference(at) < _pendingPlayWindow;
  }

  static Future<void> init({
    bool androidResumeOnClick = true,
    String? androidNotificationChannelId,
    String androidNotificationChannelName = 'Notifications',
    String? androidNotificationChannelDescription,
    Color? notificationColor,
    String androidNotificationIcon = 'mipmap/ic_launcher',
    bool androidShowNotificationBadge = false,
    bool androidNotificationClickStartsActivity = true,
    bool androidNotificationOngoing = false,
    bool androidStopForegroundOnPause = true,
    int? artDownscaleWidth,
    int? artDownscaleHeight,
    Duration fastForwardInterval = const Duration(seconds: 10),
    Duration rewindInterval = const Duration(seconds: 10),
    bool preloadArtwork = false,
    Map<String, dynamic>? androidBrowsableRootExtras,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();
    await _JustAudioBackgroundPlugin.setup(
      androidResumeOnClick: androidResumeOnClick,
      androidNotificationChannelId: androidNotificationChannelId,
      androidNotificationChannelName: androidNotificationChannelName,
      androidNotificationChannelDescription:
          androidNotificationChannelDescription,
      notificationColor: notificationColor,
      androidNotificationIcon: androidNotificationIcon,
      androidShowNotificationBadge: androidShowNotificationBadge,
      androidNotificationClickStartsActivity:
          androidNotificationClickStartsActivity,
      androidNotificationOngoing: androidNotificationOngoing,
      androidStopForegroundOnPause: androidStopForegroundOnPause,
      artDownscaleWidth: artDownscaleWidth,
      artDownscaleHeight: artDownscaleHeight,
      fastForwardInterval: fastForwardInterval,
      rewindInterval: rewindInterval,
      preloadArtwork: preloadArtwork,
      androidBrowsableRootExtras: androidBrowsableRootExtras,
    );
  }

  static set browseDelegate(AudioBrowseDelegate? delegate) {
    _audioHandler.browseDelegate = delegate;
  }

  static set shuffleModeHandler(
    Future<void> Function(AudioServiceShuffleMode mode)? handler,
  ) {
    _audioHandler.shuffleModeHandler = handler;
  }

  static void reportShuffleMode(AudioServiceShuffleMode mode) {
    _playerAudioHandler.reportShuffleMode(mode);
  }

  static set customControls(List<MediaControl> Function()? builder) {
    _playerAudioHandler.customControls = builder;
    _playerAudioHandler._broadcastStateIfActive();
  }

  static set playHandler(Future<void> Function()? handler) {
    _audioHandler.playHandler = handler;
  }

  /// Hands the media session to [handler] while audio plays on another
  /// device (a renderer, a Cast receiver, another JellyBox); null gives it
  /// back to the local player.
  static set remoteHandler(AudioHandler? handler) {
    _audioHandler.remoteHandler = handler;
  }

  static set customActionHandler(
    Future<dynamic> Function(String name, Map<String, dynamic>? extras)?
        handler,
  ) {
    _audioHandler.customActionHandler = handler;
  }

  static Future<void> setQueueTitle(String title) =>
      AudioService.setAndroidQueueTitle(title);

  static void refreshPlaybackState() {
    _playerAudioHandler._broadcastStateIfActive();
  }

  /// Keeps the session, notification and foreground service alive while the
  /// app retries a queue that failed to load. The session reports "buffering"
  /// until the app reloads or the user pauses; a pause from the notification
  /// or a car calls [onCancelled] so the app can stop retrying.
  static void holdPlayback({required void Function() onCancelled}) {
    _playerAudioHandler.hold(onCancelled);
  }

  /// Drops the playing state held through [holdPlayback], so the session and
  /// notification go away as on a normal stop.
  static void cancelPendingPlayback() {
    _playerAudioHandler.cancelHold();
  }

  static bool get holdingPlayback => _playerAudioHandler._holding;
}

class _BrowsingSwitchAudioHandler extends SwitchAudioHandler {
  _BrowsingSwitchAudioHandler() : super(BaseAudioHandler());

  AudioHandler? _remote;

  bool get _awaitingPlayer =>
      _remote == null && !identical(inner, _playerAudioHandler);

  Future<void> Function()? playHandler;

  set remoteHandler(AudioHandler? handler) {
    if (identical(_remote, handler)) return;
    _remote = handler;
    debugPrint('[Session] remote handler ${handler == null ? 'off' : 'on'}');
    if (handler != null) {
      inner = handler;
      return;
    }
    _playerAudioHandler.androidPlaybackInfo.add(LocalAndroidPlaybackInfo());
    inner = _playerAudioHandler;
  }

  void playerReady() {
    if (_remote == null) inner = _playerAudioHandler;
  }

  @override
  Future<void> play() async {
    if (_remote != null) return inner.play();
    if (_awaitingPlayer) {
      debugPrint('[Session] play arrived before the player; remembered');
      return JustAudioBackground.rememberPlay();
    }
    final handler = playHandler;
    debugPrint(
      '[Session] play via ${handler == null ? 'handler' : 'app'} '
      '(playing=${_playerAudioHandler._playing}, '
      'holding=${_playerAudioHandler._holding})',
    );
    if (handler == null) return super.play();
    return handler();
  }

  @override
  Future<void> click([MediaButton button = MediaButton.media]) async {
    debugPrint(
      '[Session] media button $button '
      '(playing=${_playerAudioHandler._playing}, '
      'awaitingPlayer=$_awaitingPlayer)',
    );
    if (_remote == null &&
        button == MediaButton.media &&
        !_playerAudioHandler._playing) {
      return play();
    }
    return super.click(button);
  }

  final _childrenSubjects = <String, BehaviorSubject<Map<String, dynamic>>>{};
  AudioBrowseDelegate? _browseDelegate;
  StreamSubscription<String?>? _childrenChangedSubscription;
  Future<void> Function(AudioServiceShuffleMode mode)? shuffleModeHandler;
  Future<dynamic> Function(String name, Map<String, dynamic>? extras)?
      customActionHandler;

  @override
  Future<dynamic> customAction(String name, [Map<String, dynamic>? extras]) {
    final handler = customActionHandler;
    if (handler == null) return super.customAction(name, extras);
    return handler(name, extras);
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) {
    final handler = shuffleModeHandler;
    if (handler == null) return super.setShuffleMode(shuffleMode);
    return handler(shuffleMode);
  }

  set browseDelegate(AudioBrowseDelegate? delegate) {
    _childrenChangedSubscription?.cancel();
    _childrenChangedSubscription = null;
    _browseDelegate = delegate;
    if (delegate == null) return;
    _childrenChangedSubscription =
        delegate.childrenChanged.listen(_notifyChildrenChanged);
    _notifyChildrenChanged(null);
  }

  void _notifyChildrenChanged(String? parentMediaId) {
    if (parentMediaId == null) {
      for (final subject in _childrenSubjects.values) {
        subject.add(<String, dynamic>{});
      }
    } else {
      _childrenSubjects[parentMediaId]?.add(<String, dynamic>{});
    }
  }

  @override
  Future<List<MediaItem>> getChildren(
    String parentMediaId, [
    Map<String, dynamic>? options,
  ]) {
    final delegate = _browseDelegate;
    if (delegate == null) return super.getChildren(parentMediaId, options);
    return delegate.getChildren(parentMediaId, options);
  }

  @override
  // ignore: must_call_super
  ValueStream<Map<String, dynamic>> subscribeToChildren(String parentMediaId) {
    return _childrenSubjects.putIfAbsent(
      parentMediaId,
      BehaviorSubject<Map<String, dynamic>>.new,
    );
  }

  @override
  Future<MediaItem?> getMediaItem(String mediaId) {
    final delegate = _browseDelegate;
    if (delegate == null) return super.getMediaItem(mediaId);
    return delegate.getMediaItem(mediaId);
  }

  @override
  Future<List<MediaItem>> search(
    String query, [
    Map<String, dynamic>? extras,
  ]) {
    final delegate = _browseDelegate;
    if (delegate == null) return super.search(query, extras);
    return delegate.search(query, extras);
  }

  @override
  Future<void> playFromMediaId(
    String mediaId, [
    Map<String, dynamic>? extras,
  ]) {
    final delegate = _browseDelegate;
    if (delegate == null) return super.playFromMediaId(mediaId, extras);
    return delegate.playFromMediaId(mediaId, extras);
  }

  @override
  Future<void> playFromSearch(
    String query, [
    Map<String, dynamic>? extras,
  ]) {
    final delegate = _browseDelegate;
    if (delegate == null) return super.playFromSearch(query, extras);
    return delegate.playFromSearch(query, extras);
  }
}

class _JustAudioBackgroundPlugin extends JustAudioPlatform {
  static Future<void> setup({
    bool androidResumeOnClick = true,
    String? androidNotificationChannelId,
    String androidNotificationChannelName = 'Notifications',
    String? androidNotificationChannelDescription,
    Color? notificationColor,
    String androidNotificationIcon = 'mipmap/ic_launcher',
    bool androidShowNotificationBadge = false,
    bool androidNotificationClickStartsActivity = true,
    bool androidNotificationOngoing = false,
    bool androidStopForegroundOnPause = true,
    int? artDownscaleWidth,
    int? artDownscaleHeight,
    Duration fastForwardInterval = const Duration(seconds: 10),
    Duration rewindInterval = const Duration(seconds: 10),
    bool preloadArtwork = false,
    Map<String, dynamic>? androidBrowsableRootExtras,
  }) async {
    _platform = JustAudioPlatform.instance;
    JustAudioPlatform.instance = _JustAudioBackgroundPlugin();
    _audioHandler = await AudioService.init(
      builder: _BrowsingSwitchAudioHandler.new,
      config: AudioServiceConfig(
        androidResumeOnClick: androidResumeOnClick,
        androidNotificationChannelId: androidNotificationChannelId,
        androidNotificationChannelName: androidNotificationChannelName,
        androidNotificationChannelDescription:
            androidNotificationChannelDescription,
        notificationColor: notificationColor,
        androidNotificationIcon: androidNotificationIcon,
        androidShowNotificationBadge: androidShowNotificationBadge,
        androidNotificationClickStartsActivity:
            androidNotificationClickStartsActivity,
        androidNotificationOngoing: androidNotificationOngoing,
        androidStopForegroundOnPause: androidStopForegroundOnPause,
        artDownscaleWidth: artDownscaleWidth,
        artDownscaleHeight: artDownscaleHeight,
        fastForwardInterval: fastForwardInterval,
        rewindInterval: rewindInterval,
        preloadArtwork: preloadArtwork,
        androidBrowsableRootExtras: androidBrowsableRootExtras,
      ),
    );
  }

  _JustAudioPlayer? _player;
  String? _playerId;

  _JustAudioBackgroundPlugin();

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) async {
    final previous = _playerId;
    if (previous != null) {
      debugPrint(
        '[Session] a new player arrived while $previous was never disposed; '
        'replacing it',
      );
      final player = _player;
      _player = null;
      _playerId = null;
      await player?.release();
    }
    _playerId = request.id;
    _player ??= _JustAudioPlayer(initRequest: request);
    return _player!;
  }

  @override
  Future<DisposePlayerResponse> disposePlayer(
      DisposePlayerRequest request) async {
    if (request.id == _playerId) {
      _playerId = null;
      final player = _player;
      _player = null;
      await player?.release();
    }
    return DisposePlayerResponse();
  }

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
      DisposeAllPlayersRequest request) async {
    final player = _player;
    _player = null;
    await player?.release();
    return DisposeAllPlayersResponse();
  }
}

final _PlayerAudioHandler _playerAudioHandler = _PlayerAudioHandler();

class _JustAudioPlayer extends AudioPlayerPlatform {
  final InitRequest initRequest;
  final eventController =
      StreamController<PlaybackEventMessage>.broadcast(sync: true);
  final playerDataController =
      StreamController<PlayerDataMessage>.broadcast(sync: true);

  _JustAudioPlayer({required this.initRequest}) : super(initRequest.id) {
    eventController.onCancel = _playerAudioHandler.cancelStreamSubscriptions;
    _playerAudioHandler._initPlayer(initRequest);
    _audioHandler.playerReady();
    _playerAudioHandler.customEvent
        .whereType<PlaybackEventMessage>()
        .listen(eventController.add);
    _playerAudioHandler.customEvent
        .whereType<_PlayingEvent>()
        .map((event) => event.playing)
        .distinct()
        .listen((playing) {
      playerDataController.add(PlayerDataMessage(playing: playing));
    });
  }

  PlaybackState get playbackState =>
      _playerAudioHandler.playbackState.nvalue!;

  Future<void> release() async {
    await _playerAudioHandler.stop();
  }

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream =>
      eventController.stream;

  @override
  Stream<PlayerDataMessage> get playerDataMessageStream =>
      playerDataController.stream;

  @override
  Future<LoadResponse> load(LoadRequest request) =>
      _playerAudioHandler.customLoad(request);

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    await _playerAudioHandler.play();
    return PlayResponse();
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    await _playerAudioHandler.pause();
    return PauseResponse();
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) =>
      _playerAudioHandler.customSetVolume(request);

  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async {
    await _playerAudioHandler.setSpeed(request.speed);
    return SetSpeedResponse();
  }

  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async {
    await _playerAudioHandler.customSetPitch(request);
    return SetPitchResponse();
  }

  @override
  Future<SetSkipSilenceResponse> setSkipSilence(
      SetSkipSilenceRequest request) async {
    await _playerAudioHandler.customSetSkipSilence(request);
    return SetSkipSilenceResponse();
  }

  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async {
    await _playerAudioHandler
        .setRepeatMode(AudioServiceRepeatMode.values[request.loopMode.index]);
    return SetLoopModeResponse();
  }

  @override
  Future<SetShuffleModeResponse> setShuffleMode(
      SetShuffleModeRequest request) async {
    await _audioHandler.setShuffleMode(
        AudioServiceShuffleMode.values[request.shuffleMode.index]);
    return SetShuffleModeResponse();
  }

  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(
          SetShuffleOrderRequest request) =>
      _playerAudioHandler.customSetShuffleOrder(request);

  @override
  Future<SetWebCrossOriginResponse> setWebCrossOrigin(
      SetWebCrossOriginRequest request) async {
    _playerAudioHandler.customSetWebCrossOrigin(request);
    return SetWebCrossOriginResponse();
  }

  @override
  Future<SetWebSinkIdResponse> setWebSinkId(SetWebSinkIdRequest request) {
    _playerAudioHandler.customSetWebSinkId(request);
    throw SetWebSinkIdResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) =>
      _playerAudioHandler.customPlayerSeek(request);

  @override
  Future<ConcatenatingInsertAllResponse> concatenatingInsertAll(
          ConcatenatingInsertAllRequest request) =>
      _playerAudioHandler.customConcatenatingInsertAll(request);

  @override
  Future<ConcatenatingRemoveRangeResponse> concatenatingRemoveRange(
          ConcatenatingRemoveRangeRequest request) =>
      _playerAudioHandler.customConcatenatingRemoveRange(request);

  @override
  Future<ConcatenatingMoveResponse> concatenatingMove(
          ConcatenatingMoveRequest request) =>
      _playerAudioHandler.customConcatenatingMove(request);

  @override
  Future<SetAndroidAudioAttributesResponse> setAndroidAudioAttributes(
          SetAndroidAudioAttributesRequest request) =>
      _playerAudioHandler.customSetAndroidAudioAttributes(request);

  @override
  Future<SetAutomaticallyWaitsToMinimizeStallingResponse>
      setAutomaticallyWaitsToMinimizeStalling(
              SetAutomaticallyWaitsToMinimizeStallingRequest request) =>
          _playerAudioHandler
              .customSetAutomaticallyWaitsToMinimizeStalling(request);

  @override
  Future<AndroidEqualizerBandSetGainResponse> androidEqualizerBandSetGain(
          AndroidEqualizerBandSetGainRequest request) =>
      _playerAudioHandler.customAndroidEqualizerBandSetGain(request);

  @override
  Future<AndroidEqualizerGetParametersResponse> androidEqualizerGetParameters(
          AndroidEqualizerGetParametersRequest request) =>
      _playerAudioHandler.customAndroidEqualizerGetParameters(request);

  @override
  Future<AndroidLoudnessEnhancerSetTargetGainResponse>
      androidLoudnessEnhancerSetTargetGain(
              AndroidLoudnessEnhancerSetTargetGainRequest request) =>
          _playerAudioHandler
              .customAndroidLoudnessEnhancerSetTargetGain(request);

  @override
  Future<AudioEffectSetEnabledResponse> audioEffectSetEnabled(
          AudioEffectSetEnabledRequest request) =>
      _playerAudioHandler.customAudioEffectSetEnabled(request);

  @override
  Future<SetAllowsExternalPlaybackResponse> setAllowsExternalPlayback(
          SetAllowsExternalPlaybackRequest request) =>
      _playerAudioHandler.customSetAllowsExternalPlayback(request);

  @override
  Future<SetCanUseNetworkResourcesForLiveStreamingWhilePausedResponse>
      setCanUseNetworkResourcesForLiveStreamingWhilePaused(
              SetCanUseNetworkResourcesForLiveStreamingWhilePausedRequest
                  request) =>
          _playerAudioHandler
              .customSetCanUseNetworkResourcesForLiveStreamingWhilePaused(
                  request);

  @override
  Future<SetPreferredPeakBitRateResponse> setPreferredPeakBitRate(
          SetPreferredPeakBitRateRequest request) =>
      _playerAudioHandler.customSetPreferredPeakBitRate(request);
}

class _PlayerAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final _lock = Lock();
  var _playerCompleter = _ValueCompleter<AudioPlayerPlatform>();
  PlaybackEventMessage _justAudioEvent = PlaybackEventMessage(
    processingState: ProcessingStateMessage.idle,
    updateTime: DateTime.now(),
    updatePosition: Duration.zero,
    bufferedPosition: Duration.zero,
    duration: null,
    icyMetadata: null,
    currentIndex: null,
    androidAudioSessionId: null,
  );
  AudioSourceMessage? _source;
  bool _playing = false;
  // Set by the app through holdPlayback while it retries a queue that failed
  // to load. The session keeps reporting "buffering" instead of idle so the
  // foreground service, notification and metadata survive until the app has
  // reloaded or the user has paused.
  bool _holding = false;
  void Function()? _onHoldCancelled;
  // Whether the current native player has been told to play. A held session
  // reports playing before any player exists, so the real play that follows
  // a successful reload must still reach the player.
  bool _playerPlaying = false;
  double _speed = 1.0;
  _Seeker? _seeker;
  AudioServiceRepeatMode _repeatMode = AudioServiceRepeatMode.none;
  AudioServiceShuffleMode _shuffleMode = AudioServiceShuffleMode.none;
  AudioServiceShuffleMode? _reportedShuffleMode;
  List<MediaControl> Function()? customControls;

  void reportShuffleMode(AudioServiceShuffleMode mode) {
    if (_reportedShuffleMode == mode) return;
    _reportedShuffleMode = mode;
    _broadcastStateIfActive();
  }

  List<int> _shuffleIndices = [];
  List<int> _shuffleIndicesInv = [];
  List<int> _effectiveIndices = [];
  List<int> _effectiveIndicesInv = [];

  static const nativeStartTimeout = Duration(seconds: 10);
  static const nativeDisposeTimeout = Duration(seconds: 2);

  InitRequest? _lastInitRequest;
  bool _starting = false;

  Future<AudioPlayerPlatform> get _player => _playerCompleter.future;
  int? index;
  MediaItem? get currentMediaItem =>
      index != null && index! >= 0 && index! < currentQueue.length
          ? currentQueue[index!]
          : null;

  List<MediaItem> get currentQueue => queue.value;
  StreamSubscription<TrackInfo>? _trackInfoSubscription;

  Future<void> _initPlayer(InitRequest initRequest) async {
    _lastInitRequest = initRequest;
    final completer = _playerCompleter;
    _starting = true;
    final AudioPlayerPlatform player;
    try {
      player = await _platform.init(initRequest).timeout(nativeStartTimeout);
    } on Object catch (error) {
      if (identical(completer, _playerCompleter)) _starting = false;
      debugPrint('[Session] the native player did not start: $error');
      return;
    }
    await _lock.synchronized(() async {
      if (!identical(completer, _playerCompleter) ||
          completer.value != null) {
        debugPrint('[Session] dropping a native player that started late');
        unawaited(_disposeNative(player));
        return;
      }
      _starting = false;
      _playerPlaying = false;
      completer.complete(player);
      final playbackEventMessageStream = player.playbackEventMessageStream;
      _trackInfoSubscription = playbackEventMessageStream
          .map((event) {
            index = event.currentIndex ?? _justAudioEvent.currentIndex;
            if (event.errorCode != null) {
              debugPrint(
                '[Session] player error ${event.errorCode}: '
                '${event.errorMessage} (playing=$_playing)',
              );
            } else if (event.processingState != ProcessingStateMessage.idle) {
              _holding = false;
            }
            _justAudioEvent = event;
            customEvent.add(event);
            _broadcastState();
            return event;
          })
          .map((event) => TrackInfo(event.currentIndex, event.duration))
          .distinct()
          .debounceTime(const Duration(milliseconds: 100))
          .map((track) {
            // Platform may send us a null duration on dispose, which we should
            // ignore.
            final currentMediaItem = this.currentMediaItem;
            if (currentMediaItem != null) {
              if (track.duration == null &&
                  currentMediaItem.duration != null) {
                return TrackInfo(track.index, currentMediaItem.duration);
              }
            }
            return track;
          })
          .distinct()
          .listen((track) {
            if (currentMediaItem != null && index != null) {
              if (track.duration != currentMediaItem!.duration &&
                  (index! < queue.nvalue!.length && track.duration != null)) {
                currentQueue[index!] =
                    currentQueue[index!].copyWith(duration: track.duration);
                queue.add(currentQueue);
              }
              mediaItem.add(currentMediaItem!);
            }
          }, onError: (Object e, [StackTrace? st]) {});
    });
  }

  Future<AudioPlayerPlatform> _loadablePlayer() {
    final request = _lastInitRequest;
    if (_playerCompleter.value == null && !_starting && request != null) {
      debugPrint('[Session] no native player for a load; starting one');
      unawaited(_initPlayer(request));
    }
    return _player;
  }

  Future<void> _disposeNative(AudioPlayerPlatform player) async {
    try {
      await _platform
          .disposePlayer(DisposePlayerRequest(id: player.id))
          .timeout(nativeDisposeTimeout);
    } on TimeoutException {
      debugPrint(
        '[Session] the native player did not dispose in '
        '${nativeDisposeTimeout.inSeconds}s; leaving it behind',
      );
    } on Object catch (error) {
      debugPrint('[Session] disposing the native player failed: $error');
    }
  }

  Future<void> cancelStreamSubscriptions() async {
    final trackInfoSubscription = _trackInfoSubscription;
    if (trackInfoSubscription != null) {
      _trackInfoSubscription = null;
      await trackInfoSubscription.cancel();
    }
  }

  @override
  Future<void> updateQueue(List<MediaItem> queue) async {
    this.queue.add(queue);
    if (mediaItem.nvalue == null &&
        index != null &&
        index! >= 0 &&
        index! < queue.length) {
      mediaItem.add(queue[index!]);
    }
  }

  Future<LoadResponse> customLoad(LoadRequest request) async {
    _source = request.audioSourceMessage;
    _updateShuffleIndices();
    _updateQueue();
    final response = await (await _loadablePlayer()).load(LoadRequest(
      audioSourceMessage: _source!,
      initialPosition: request.initialPosition,
      initialIndex: request.initialIndex,
    ));
    return LoadResponse(duration: response.duration);
  }

  Future<SetVolumeResponse> customSetVolume(SetVolumeRequest request) async =>
      await (await _player).setVolume(request);

  Future<SetSpeedResponse> customSetSpeed(SetSpeedRequest request) async =>
      await (await _player).setSpeed(request);

  Future<SetPitchResponse> customSetPitch(SetPitchRequest request) async =>
      await (await _player).setPitch(request);

  Future<SetSkipSilenceResponse> customSetSkipSilence(
          SetSkipSilenceRequest request) async =>
      await (await _player).setSkipSilence(request);

  Future<SeekResponse> customPlayerSeek(SeekRequest request) async =>
      await (await _player).seek(request);

  Future<SetShuffleOrderResponse> customSetShuffleOrder(
      SetShuffleOrderRequest request) async {
    _source = request.audioSourceMessage;
    _updateShuffleIndices();
    _broadcastStateIfActive();
    return await (await _player).setShuffleOrder(SetShuffleOrderRequest(
      audioSourceMessage: _source!,
    ));
  }

  Future<SetWebCrossOriginResponse> customSetWebCrossOrigin(
      SetWebCrossOriginRequest request) async {
    return await (await _player).setWebCrossOrigin(request);
  }

  Future<SetWebSinkIdResponse> customSetWebSinkId(
      SetWebSinkIdRequest request) async {
    return await (await _player).setWebSinkId(request);
  }

  Future<ConcatenatingInsertAllResponse> customConcatenatingInsertAll(
      ConcatenatingInsertAllRequest request) async {
    final cat = _source!.findCat(request.id)!;
    cat.children.insertAll(request.index, request.children);
    cat.shuffleOrder
        .replaceRange(0, cat.shuffleOrder.length, request.shuffleOrder);
    _updateShuffleIndices();
    _broadcastStateIfActive();
    _updateQueue();
    return await (await _player).concatenatingInsertAll(request);
  }

  Future<ConcatenatingRemoveRangeResponse> customConcatenatingRemoveRange(
      ConcatenatingRemoveRangeRequest request) async {
    final cat = _source!.findCat(request.id)!;
    cat.children.removeRange(request.startIndex, request.endIndex);
    cat.shuffleOrder
        .replaceRange(0, cat.shuffleOrder.length, request.shuffleOrder);
    _updateShuffleIndices();
    _broadcastStateIfActive();
    _updateQueue();
    return await (await _player).concatenatingRemoveRange(request);
  }

  Future<ConcatenatingMoveResponse> customConcatenatingMove(
      ConcatenatingMoveRequest request) async {
    final cat = _source!.findCat(request.id)!;
    cat.children
        .insert(request.newIndex, cat.children.removeAt(request.currentIndex));
    cat.shuffleOrder
        .replaceRange(0, cat.shuffleOrder.length, request.shuffleOrder);
    _updateShuffleIndices();
    _broadcastStateIfActive();
    _updateQueue();
    return await (await _player).concatenatingMove(request);
  }

  Future<SetAndroidAudioAttributesResponse> customSetAndroidAudioAttributes(
          SetAndroidAudioAttributesRequest request) async =>
      await (await _player).setAndroidAudioAttributes(request);

  Future<SetAutomaticallyWaitsToMinimizeStallingResponse>
      customSetAutomaticallyWaitsToMinimizeStalling(
              SetAutomaticallyWaitsToMinimizeStallingRequest request) async =>
          await (await _player)
              .setAutomaticallyWaitsToMinimizeStalling(request);

  Future<AndroidEqualizerBandSetGainResponse> customAndroidEqualizerBandSetGain(
          AndroidEqualizerBandSetGainRequest request) async =>
      await (await _player).androidEqualizerBandSetGain(request);

  Future<AndroidEqualizerGetParametersResponse>
      customAndroidEqualizerGetParameters(
              AndroidEqualizerGetParametersRequest request) async =>
          await (await _player).androidEqualizerGetParameters(request);

  Future<AndroidLoudnessEnhancerSetTargetGainResponse>
      customAndroidLoudnessEnhancerSetTargetGain(
              AndroidLoudnessEnhancerSetTargetGainRequest request) async =>
          await (await _player).androidLoudnessEnhancerSetTargetGain(request);

  Future<AudioEffectSetEnabledResponse> customAudioEffectSetEnabled(
          AudioEffectSetEnabledRequest request) async =>
      await (await _player).audioEffectSetEnabled(request);

  Future<SetAllowsExternalPlaybackResponse> customSetAllowsExternalPlayback(
          SetAllowsExternalPlaybackRequest request) async =>
      await (await _player).setAllowsExternalPlayback(request);

  Future<SetCanUseNetworkResourcesForLiveStreamingWhilePausedResponse>
      customSetCanUseNetworkResourcesForLiveStreamingWhilePaused(
              SetCanUseNetworkResourcesForLiveStreamingWhilePausedRequest
                  request) async =>
          await (await _player)
              .setCanUseNetworkResourcesForLiveStreamingWhilePaused(request);

  Future<SetPreferredPeakBitRateResponse> customSetPreferredPeakBitRate(
          SetPreferredPeakBitRateRequest request) async =>
      await (await _player).setPreferredPeakBitRate(request);

  void _updateQueue() {
    assert(sequence.every((source) => source.tag is MediaItem),
        'Error : When using just_audio_background, you should always set a MediaItem tag on every AudioSource. See AudioSource.uri documentation for more information.');
    queue.add(sequence.map((source) => source.tag as MediaItem).toList());
  }

  void _updateShuffleIndices() {
    _shuffleIndices = _source?.shuffleIndices ?? [];
    _effectiveIndices = _shuffleMode != AudioServiceShuffleMode.none
        ? _shuffleIndices
        : List.generate(sequence.length, (i) => i);
    _shuffleIndicesInv = List.filled(_effectiveIndices.length, 0);
    for (var i = 0; i < _effectiveIndices.length; i++) {
      _shuffleIndicesInv[_effectiveIndices[i]] = i;
    }
    _effectiveIndicesInv = _shuffleMode != AudioServiceShuffleMode.none
        ? _shuffleIndicesInv
        : List.generate(sequence.length, (i) => i);
  }

  List<IndexedAudioSourceMessage> get sequence => _source?.sequence ?? [];
  List<int> get shuffleIndices => _shuffleIndices;
  List<int> get effectiveIndices => _effectiveIndices;
  List<int> get shuffleIndicesInv => _shuffleIndicesInv;
  List<int> get effectiveIndicesInv => _effectiveIndicesInv;
  int? get nextIndex => getRelativeIndex(1);
  int? get previousIndex => getRelativeIndex(-1);
  bool get hasNext => nextIndex != null;
  bool get hasPrevious => previousIndex != null;

  int? getRelativeIndex(int offset) {
    if (currentQueue.isEmpty || index == null) return null;
    if (_repeatMode == AudioServiceRepeatMode.one) return index;
    if (effectiveIndices.isEmpty) return null;
    if (index! >= effectiveIndicesInv.length) return null;
    final invPos = effectiveIndicesInv[index!];
    var newInvPos = invPos + offset;
    if (newInvPos >= effectiveIndices.length || newInvPos < 0) {
      if (_repeatMode == AudioServiceRepeatMode.all) {
        newInvPos %= effectiveIndices.length;
      } else {
        return null;
      }
    }
    final result = effectiveIndices[newInvPos];
    return result;
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    (await _player).seek(SeekRequest(position: Duration.zero, index: index));
  }

  @override
  Future<void> skipToNext() async {
    if (hasNext) {
      await skipToQueueItem(nextIndex!);
    }
  }

  @override
  Future<void> skipToPrevious() async {
    // LOCAL PATCH (JellyBox): restart the current track if we're more than 3s
    // into it (or there's no earlier track), otherwise skip to the previous
    // track. Matches the in-app prev button (SmartPrevious.smartSeekToPrevious)
    // so lock-screen / media-control "previous" behaves the same everywhere.
    // Upstream just called skipToQueueItem(previousIndex!) unconditionally.
    const restartThreshold = Duration(seconds: 3);
    if (currentPosition > restartThreshold || !hasPrevious) {
      await seek(Duration.zero);
    } else {
      await skipToQueueItem(previousIndex!);
    }
  }

  @override
  Future<void> play() async {
    if (_justAudioEvent.processingState == ProcessingStateMessage.completed) {
      await skipToQueueItem(0);
    }
    debugPrint(
      '[Session] handler play (playing=$_playing, '
      'playerPlaying=$_playerPlaying, holding=$_holding, '
      'player=${_playerCompleter.value != null})',
    );
    if (!_playing || !_playerPlaying) {
      _updatePosition();
      if (!_playing) customEvent.add(_PlayingEvent(_playing = true));
      _broadcastState();
      _playerPlaying = true;
      await (await _player).play(PlayRequest());
    }
  }

  @override
  Future<void> pause() async {
    debugPrint(
      '[Session] handler pause (holding=$_holding, '
      'player=${_playerCompleter.value != null})',
    );
    _updatePosition();
    final cancelled = _onHoldCancelled;
    _holding = false;
    _onHoldCancelled = null;
    customEvent.add(_PlayingEvent(_playing = false));
    _playerPlaying = false;
    _broadcastState();
    final player = _playerCompleter.value;
    if (player != null) await player.pause(PauseRequest());
    cancelled?.call();
  }

  void hold(void Function() onCancelled) {
    _onHoldCancelled = onCancelled;
    if (_holding && _playing) return;
    debugPrint('[Session] holding the session (playing=$_playing)');
    _holding = true;
    if (!_playing) customEvent.add(_PlayingEvent(_playing = true));
    _broadcastState();
  }

  void cancelHold() {
    if (!_holding) return;
    debugPrint('[Session] releasing the held session');
    _holding = false;
    _onHoldCancelled = null;
    customEvent.add(_PlayingEvent(_playing = false));
    _broadcastState();
  }

  void _updatePosition() {
    _justAudioEvent = _justAudioEvent.copyWith(
      updatePosition: currentPosition,
      updateTime: DateTime.now(),
    );
  }

  @override
  Future<void> seek(Duration position) async =>
      await (await _player).seek(SeekRequest(position: position));

  @override
  Future<void> setSpeed(double speed) async {
    _speed = speed;
    await (await _player).setSpeed(SetSpeedRequest(speed: speed));
  }

  @override
  Future<void> fastForward() =>
      _seekRelative(AudioService.config.fastForwardInterval);

  @override
  Future<void> rewind() => _seekRelative(-AudioService.config.rewindInterval);

  @override
  Future<void> seekForward(bool begin) async => _seekContinuously(begin, 1);

  @override
  Future<void> seekBackward(bool begin) async => _seekContinuously(begin, -1);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    _repeatMode = repeatMode;
    _broadcastStateIfActive();
    (await _player).setLoopMode(SetLoopModeRequest(
        loopMode: LoopModeMessage
            .values[min(LoopModeMessage.values.length - 1, repeatMode.index)]));
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    _shuffleMode = shuffleMode;
    _updateShuffleIndices();
    _broadcastStateIfActive();
    (await _player).setShuffleMode(SetShuffleModeRequest(
        shuffleMode: ShuffleModeMessage.values[
            min(ShuffleModeMessage.values.length - 1, shuffleMode.index)]));
  }

  @override
  Future<void> stop() async {
    final player = await _lock.synchronized(() {
      final player = _playerCompleter.value;
      debugPrint(
        '[Session] handler stop (player=${player != null}, '
        'starting=$_starting, holding=$_holding)',
      );
      _playerCompleter = _ValueCompleter<AudioPlayerPlatform>();
      _starting = false;
      if (player == null) return null;
      unawaited(cancelStreamSubscriptions());
      _updatePosition();
      if (!_holding) customEvent.add(_PlayingEvent(_playing = false));
      _playerPlaying = false;
      _justAudioEvent = _justAudioEvent.copyWith(
        processingState: ProcessingStateMessage.idle,
      );
      _broadcastState();
      return player;
    });
    if (player != null) await _disposeNative(player);
  }

  Duration get currentPosition {
    if (_playing &&
        _justAudioEvent.processingState == ProcessingStateMessage.ready) {
      return Duration(
          milliseconds: (_justAudioEvent.updatePosition.inMilliseconds +
                  ((DateTime.now().millisecondsSinceEpoch -
                          _justAudioEvent.updateTime.millisecondsSinceEpoch) *
                      _speed))
              .toInt());
    } else {
      return _justAudioEvent.updatePosition;
    }
  }

  /// Jumps away from the current position by [offset].
  Future<void> _seekRelative(Duration offset) async {
    var newPosition = currentPosition + offset;
    // Make sure we don't jump out of bounds.
    if (newPosition < Duration.zero) newPosition = Duration.zero;
    if (newPosition > currentMediaItem!.duration!) {
      newPosition = currentMediaItem!.duration!;
    }
    // Perform the jump via a seek.
    await (await _player).seek(SeekRequest(position: newPosition));
  }

  /// Begins or stops a continuous seek in [direction]. After it begins it will
  /// continue seeking forward or backward by 10 seconds within the audio, at
  /// intervals of 1 second in app time.
  void _seekContinuously(bool begin, int direction) {
    _seeker?.stop();
    if (begin) {
      _seeker = _Seeker(this, Duration(seconds: 10 * direction),
          const Duration(seconds: 1), currentMediaItem!.duration!)
        ..start();
    }
  }

  void _broadcastStateIfActive() {
    if (_justAudioEvent.processingState != ProcessingStateMessage.idle) {
      _broadcastState();
    }
  }

  /// Broadcasts the current state to all clients.
  void _broadcastState() {
    final held = _holding &&
        (_justAudioEvent.errorCode != null ||
            _justAudioEvent.processingState == ProcessingStateMessage.idle);
    final transport = [
      MediaControl.skipToPrevious,
      if (_playing) MediaControl.pause else MediaControl.play,
      MediaControl.skipToNext,
    ];
    final controls = [...transport, ...?customControls?.call()];
    playbackState.add(playbackState.nvalue!.copyWith(
      controls: controls,
      systemActions: {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.setRepeatMode,
        MediaAction.setShuffleMode,
      },
      repeatMode: _repeatMode,
      shuffleMode: _reportedShuffleMode ?? _shuffleMode,
      androidCompactActionIndices: List.generate(transport.length, (i) => i),
      processingState: held
          ? AudioProcessingState.buffering
          : _justAudioEvent.errorCode != null
              ? AudioProcessingState.error
              : const {
                    ProcessingStateMessage.idle: AudioProcessingState.idle,
                    ProcessingStateMessage.loading:
                        AudioProcessingState.loading,
                    ProcessingStateMessage.buffering:
                        AudioProcessingState.buffering,
                    ProcessingStateMessage.ready: AudioProcessingState.ready,
                    ProcessingStateMessage.completed:
                        AudioProcessingState.completed,
                  }[_justAudioEvent.processingState] ??
                  AudioProcessingState.idle,
      playing: held ||
          _playing &&
              !{ProcessingStateMessage.idle, ProcessingStateMessage.completed}
                  .contains(_justAudioEvent.processingState),
      updatePosition: currentPosition,
      bufferedPosition: _justAudioEvent.bufferedPosition,
      speed: _speed,
      queueIndex: _justAudioEvent.currentIndex,
      errorCode: _justAudioEvent.errorCode,
      errorMessage: _justAudioEvent.errorMessage,
    ));
  }
}

class _Seeker {
  final _PlayerAudioHandler handler;
  final Duration positionInterval;
  final Duration stepInterval;
  final Duration duration;
  bool _running = false;

  _Seeker(
    this.handler,
    this.positionInterval,
    this.stepInterval,
    this.duration,
  );

  Future<void> start() async {
    _running = true;
    while (_running) {
      Duration newPosition = handler.currentPosition + positionInterval;
      if (newPosition < Duration.zero) newPosition = Duration.zero;
      if (newPosition > duration) newPosition = duration;
      handler.seek(newPosition);
      await Future<dynamic>.delayed(stepInterval);
    }
  }

  void stop() {
    _running = false;
  }
}

extension _PlaybackEventMessageExtension on PlaybackEventMessage {
  PlaybackEventMessage copyWith({
    ProcessingStateMessage? processingState,
    DateTime? updateTime,
    Duration? updatePosition,
    Duration? bufferedPosition,
    Duration? duration,
    IcyMetadataMessage? icyMetadata,
    int? currentIndex,
    int? androidAudioSessionId,
  }) =>
      PlaybackEventMessage(
        processingState: processingState ?? this.processingState,
        updateTime: updateTime ?? this.updateTime,
        updatePosition: updatePosition ?? this.updatePosition,
        bufferedPosition: bufferedPosition ?? this.bufferedPosition,
        duration: duration ?? this.duration,
        icyMetadata: icyMetadata ?? this.icyMetadata,
        currentIndex: currentIndex ?? this.currentIndex,
        androidAudioSessionId:
            androidAudioSessionId ?? this.androidAudioSessionId,
      );
}

extension AudioSourceExtension on AudioSourceMessage {
  ConcatenatingAudioSourceMessage? findCat(String id) {
    final self = this;
    if (self is ConcatenatingAudioSourceMessage) {
      if (self.id == id) return self;
      return self.children
          .map((child) => child.findCat(id))
          .firstWhere((cat) => cat != null, orElse: () => null);
    } else if (self is LoopingAudioSourceMessage) {
      return self.child.findCat(id);
    } else {
      return null;
    }
  }

  List<IndexedAudioSourceMessage> get sequence {
    final self = this;
    if (self is ConcatenatingAudioSourceMessage) {
      return self.children.expand((child) => child.sequence).toList();
    } else if (self is LoopingAudioSourceMessage) {
      return List.generate(self.count, (i) => self.child.sequence)
          .expand((sequence) => sequence)
          .toList();
    } else {
      return [self as IndexedAudioSourceMessage];
    }
  }

  List<int> get shuffleIndices {
    final self = this;
    if (self is ConcatenatingAudioSourceMessage) {
      var offset = 0;
      final childIndicesList = <List<int>>[];
      for (final child in self.children) {
        final childIndices =
            child.shuffleIndices.map((i) => i + offset).toList();
        childIndicesList.add(childIndices);
        offset += childIndices.length;
      }
      final order = self.shuffleOrder;
      final consistent = order.length == childIndicesList.length &&
          order.toSet().length == order.length &&
          order.every((index) => index >= 0 && index < childIndicesList.length);
      if (!consistent) {
        debugPrint(
          '[Session] shuffle order $order does not fit '
          '${childIndicesList.length} children; using queue order',
        );
      }
      final indices = <int>[];
      for (final index in consistent
          ? order
          : List.generate(childIndicesList.length, (i) => i)) {
        indices.addAll(childIndicesList[index]);
      }
      return indices;
    } else if (self is LoopingAudioSourceMessage) {
      // TODO: This should combine indices of the children, like ConcatenatingAudioSource.
      // Also should be fixed in the plugin frontend.
      return List.generate(self.count, (i) => i);
    } else {
      return [0];
    }
  }
}

@immutable
class TrackInfo {
  final int? index;
  final Duration? duration;

  const TrackInfo(this.index, this.duration);

  @override
  bool operator ==(Object other) =>
      other is TrackInfo && index == other.index && duration == other.duration;

  @override
  int get hashCode => Object.hash(index, duration);

  @override
  String toString() => '($index, $duration)';
}

/// Backwards compatible extensions on rxdart's ValueStream
extension _ValueStreamExtension<T> on ValueStream<T> {
  /// Backwards compatible version of valueOrNull.
  T? get nvalue => hasValue ? value : null;
}

class _PlayingEvent {
  final bool playing;

  const _PlayingEvent(this.playing);
}

class _ValueCompleter<T> {
  final _completer = Completer<T>();
  T? value;

  void complete(T value) {
    this.value = value;
    _completer.complete(value);
  }

  Future<T> get future => _completer.future;
}
