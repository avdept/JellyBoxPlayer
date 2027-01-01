import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/audio/audio_container_mime.dart';
import 'package:jplayer/src/core/audio/audio_engine.dart';
import 'package:jplayer/src/core/audio/normalization_gain.dart';
import 'package:jplayer/src/core/audio/smart_previous.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/audio/volume_fade.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/network/stream_proxy_server.dart';
import 'package:jplayer/src/domain/playback/playback_target.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

typedef _Cursor = ({int index, Duration position});

class LocalPlaybackTarget
    implements
        PlaybackTarget,
        SwappableQueue,
        LoadFailureReporting,
        ImpreciseStreams {
  LocalPlaybackTarget(
    this._player, {
    Duration? idleStopAfter,
    bool Function()? isOnline,
    Stream<bool> Function()? onlineChanges,
    Future<void> Function()? recheckConnection,
    Future<void> Function()? beforePlay,
    int? Function()? loopbackPort,
    List<Duration> retryDelays = defaultRetryDelays,
    Duration offlineRetryEvery = const Duration(seconds: 30),
    int skipAfter = 3,
    Duration loadTimeout = defaultLoadTimeout,
    Duration stopTimeout = defaultStopTimeout,
    Duration editTimeout = defaultEditTimeout,
    Duration stallTimeout = defaultStallTimeout,
    bool? darwin,
    bool? cubicVolume,
  }) : _darwinOverride = darwin,
       _cubicVolumeOverride = cubicVolume,
       _idleStopAfter = idleStopAfter,
       _isOnline = isOnline,
       _onlineChanges = onlineChanges,
       _recheckConnection = recheckConnection,
       _beforePlay = beforePlay,
       _loopbackPort = loopbackPort,
       _retryDelays = retryDelays,
       _offlineRetryEvery = offlineRetryEvery,
       _skipAfter = skipAfter,
       _loadTimeout = loadTimeout,
       _stopTimeout = stopTimeout,
       _editTimeout = editTimeout,
       _stallTimeout = stallTimeout,
       _fade = VolumeFade.of(_player) {
    _subscriptions = [
      _player.currentIndexStream.distinct().listen((index) {
        _confirmPlayback();
        _emit();
        _onIndexChanged(index);
      }),
      _player.positionStream.listen((_) {
        _confirmPlayback();
        _onPosition();
      }),
      _player.durationStream.listen((_) => _emit()),
      _player.playerStateStream.listen((playerState) {
        _scheduleIdleStop(playerState);
        _watchForStall(playerState);
        _emit();
      }),
      _player.errorStream.listen(_onPlayerError),
      _player.loopModeStream.distinct().listen(_onLoopMode),
    ];
  }

  static const androidIdleStop = Duration(minutes: 15);

  static const positionInterval = Duration(milliseconds: 200);
  static const defaultLoadTimeout = Duration(seconds: 15);
  static const defaultStopTimeout = Duration(seconds: 5);
  static const defaultEditTimeout = Duration(seconds: 5);
  static const defaultStallTimeout = Duration(seconds: 20);
  static const beforePlayTimeout = Duration(seconds: 1);
  static const playbackProof = Duration(seconds: 10);
  static const queueWindowThreshold = 300;
  static const queueWindowBehind = 30;
  static const queueWindowAhead = 100;
  static const queueWindowMargin = 20;

  static const defaultRetryDelays = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
    Duration(seconds: 15),
    Duration(seconds: 30),
  ];

  final AudioPlayer _player;
  final VolumeFade _fade;
  final bool? _darwinOverride;
  final bool? _cubicVolumeOverride;
  final Duration? _idleStopAfter;
  final bool Function()? _isOnline;
  final Stream<bool> Function()? _onlineChanges;
  final Future<void> Function()? _recheckConnection;
  final Future<void> Function()? _beforePlay;
  final int? Function()? _loopbackPort;
  StreamSubscription<bool>? _onlineSubscription;
  final List<Duration> _retryDelays;
  final Duration _offlineRetryEvery;
  final int _skipAfter;
  final Duration _loadTimeout;
  final Duration _stopTimeout;
  final Duration _editTimeout;
  final Duration _stallTimeout;
  final _controller = StreamController<TargetPlaybackState>.broadcast();
  final _failures = StreamController<TrackLoadFailure>.broadcast();

  late final List<StreamSubscription<Object?>> _subscriptions;
  final _sincePositionEmit = Stopwatch();

  var _state = TargetPlaybackState.idle;
  var _wantsPlay = false;
  var _generation = 0;
  int? _inFlight;
  var _attempt = 0;
  int? _announcedPort;
  Object? _playRequest;
  var _exhausted = false;
  var _disposed = false;
  _Cursor? _pending;
  _Cursor? _unproven;
  _Cursor? _gaveUpAt;
  _Cursor? _streak;
  var _lastChance = false;
  var _changedDuringLoad = false;
  Timer? _retry;
  Timer? _idleStop;
  Timer? _stallCheck;
  ({Duration position, Duration buffered, DateTime since})? _stallMark;
  final _tracks = <TargetTrack>[];
  var _window = <int>[];
  Future<void> _windowOps = Future<void>.value();
  var _holdIndex = false;
  int? _lastSlot;
  Object? _seekToken;
  Duration? _seekingTo;
  var _resumeAfterSeek = false;
  var _normalization = VolumeNormalization.off;

  bool get _mpv => AudioEngine.active == AudioEngine.mpv;

  bool get _darwin =>
      _darwinOverride ?? (!_mpv && (Platform.isMacOS || Platform.isIOS));

  bool get _cubicVolume =>
      _cubicVolumeOverride ?? (_mpv || Platform.isLinux || Platform.isWindows);

  bool get retryPending => _pending != null;

  set normalization(VolumeNormalization mode) {
    if (mode == _normalization) return;
    _normalization = mode;
    _applyGain();
  }

  void _applyGain() {
    final index = _state.currentIndex;
    final track = index == null ? null : _tracks.elementAtOrNull(index);
    final factor = normalizationFactor(
      _normalization,
      trackGain: track?.trackGain,
      albumGain: track?.albumGain,
    );
    unawaited(
      _fade.setGain(_cubicVolume ? pow(factor, 1 / 3).toDouble() : factor),
    );
  }

  @override
  Stream<TrackLoadFailure> get loadFailures => _failures.stream;

  bool get _loading => _inFlight == _generation;

  bool get _healthy => _pending == null && !_loading;

  @override
  bool get holdsCurrentTrack =>
      _pending == null &&
      _player.playerState.processingState != ProcessingState.idle;

  @override
  String get id => 'local';

  @override
  String get name => S.current.thisDevice;

  @override
  PlaybackTargetKind get kind => PlaybackTargetKind.local;

  @override
  StreamTargetProfile get streamProfile =>
      StreamTargetProfile.localPlayer(isDarwin: _darwin);

  @override
  bool get supportsLocalFiles => true;

  @override
  TargetPlaybackState get state => _state;

  @override
  Stream<TargetPlaybackState> get stateStream => _controller.stream;

  @override
  Future<void> load(
    List<TargetTrack> tracks, {
    required int initialIndex,
    required Duration initialPosition,
    required bool autoPlay,
  }) async {
    _cancelRetry();
    _cancelSeek();
    _playRequest = null;
    _pending = null;
    _unproven = null;
    _gaveUpAt = null;
    _streak = null;
    _lastChance = false;
    _changedDuringLoad = false;
    _attempt = 0;
    _exhausted = false;
    _wantsPlay = autoPlay;
    debugPrint(
      '[LocalTarget] loading ${tracks.length} tracks at $initialIndex '
      '(${initialPosition.inSeconds}s, autoPlay=$autoPlay) '
      'from ${_originOf(tracks.elementAtOrNull(initialIndex))}',
    );
    _tracks
      ..clear()
      ..addAll(tracks);
    _lastSlot = null;
    _window = _windowAround(initialIndex);
    if (_window.length < _tracks.length) {
      debugPrint(
        '[LocalTarget] big queue: loading a window of ${_window.length} '
        'around index $initialIndex',
      );
    }
    final loaded = await _setSources(
      _windowSources(),
      index: _playerIndexOf(initialIndex) ?? 0,
      position: initialPosition,
    );
    if (loaded && autoPlay) unawaited(_fade.play());
  }

  Future<bool> _setSources(
    List<AudioSource> sources, {
    required int index,
    required Duration position,
  }) async {
    final exact = _preciseAt(sources, index, position);
    final generation = ++_generation;
    _inFlight = generation;
    bool current() => generation == _generation;
    final clock = Stopwatch()..start();
    try {
      await _player
          .setAudioSources(
            exact,
            initialIndex: index,
            initialPosition: position,
            preload: true,
            shuffleOrder: DefaultShuffleOrder(),
          )
          .timeout(_loadTimeout);
      if (!current()) return false;
      debugPrint(
        '[LocalTarget] loaded index $index in ${clock.elapsedMilliseconds}ms',
      );
      final pending = _pending;
      _pending = null;
      _inFlight = null;
      if (pending == null) {
        _streak = null;
        _attempt = 0;
        _unproven = null;
      } else {
        _unproven = (index: _appIndex(index) ?? index, position: position);
      }
      if (_changedDuringLoad) {
        _changedDuringLoad = false;
        unawaited(_serial(_checkStep));
      }
      return true;
    } on Object catch (error) {
      if (!current()) return false;
      debugPrint(
        error is TimeoutException
            ? '[LocalTarget] load of index $index gave no answer in '
                  '${_loadTimeout.inSeconds}s; stopping the player'
            : '[LocalTarget] load of index $index failed after '
                  '${clock.elapsedMilliseconds}ms: $error',
      );
      if (_player.playing) _wantsPlay = true;
      _holdWhileRecovering();
      await _stopPlayer();
      if (!current()) return false;
      _attempt++;
      _needsLoad(
        _appIndex(index) ?? index,
        position,
        code: error is PlayerException ? error.code : null,
      );
      return false;
    } finally {
      if (current()) _inFlight = null;
    }
  }

  Future<void> _stopPlayer() async {
    try {
      await _player.stop().timeout(_stopTimeout);
    } on TimeoutException {
      debugPrint(
        '[LocalTarget] the player did not stop in '
        '${_stopTimeout.inSeconds}s; carrying on without it',
      );
    } on Object catch (error) {
      debugPrint('[LocalTarget] stopping the player failed: $error');
    }
  }

  void _needsLoad(int index, Duration position, {int? code}) {
    _pending = (index: index, position: position);
    _streak ??= _pending;
    final failed = _tracks.elementAtOrNull(index);
    debugPrint(
      '[LocalTarget] keeping index $index (${position.inSeconds}s) pending; '
      'wantsPlay=$_wantsPlay online=${_isOnline?.call()} attempt=$_attempt',
    );
    if (!_failures.isClosed) {
      _failures.add((
        itemId: failed?.itemId,
        index: index,
        attempt: _attempt,
        code: code,
      ));
    }
    _syncHold();
    _listenForOnline();
    if (_wantsPlay) unawaited(_recheckConnection?.call());
    _emit();
    _scheduleRetry();
  }

  void _listenForOnline() {
    _onlineSubscription ??= _onlineChanges?.call().listen((online) {
      if (!online || _disposed) return;
      if (_pending != null) {
        _restart();
        return;
      }
      final gaveUpAt = _gaveUpAt;
      if (gaveUpAt == null) return;
      _gaveUpAt = null;
      debugPrint(
        '[LocalTarget] back online after giving up; '
        'trying index ${gaveUpAt.index} once more',
      );
      _exhausted = false;
      _lastChance = true;
      _wantsPlay = true;
      _pending = gaveUpAt;
      _syncHold();
      _emit();
      _restart();
    });
  }

  void _holdWhileRecovering() {
    if (_wantsPlay) {
      JustAudioBackground.holdPlayback(onCancelled: _onHoldCancelled);
    }
  }

  void _syncHold() {
    if (_pending == null) return;
    if (_wantsPlay) {
      JustAudioBackground.holdPlayback(onCancelled: _onHoldCancelled);
    } else {
      JustAudioBackground.cancelPendingPlayback();
    }
  }

  void _onHoldCancelled() {
    debugPrint('[LocalTarget] the session was paused; retries called off');
    _wantsPlay = false;
    _cancelRetry();
    unawaited(_player.pause());
    _emit();
  }

  Future<void> _onPlayerError(PlayerException error) async {
    if (_loading) return;
    final tag = _currentSource()?.tag;
    debugPrint(
      '[LocalTarget] player error: ${error.message} '
      '(player ${_player.playerState}, pending=${_pending != null}, '
      'song=${tag is MediaItem ? '${tag.id} "${tag.title}"' : 'unknown'})',
    );
    if (_player.playing) _wantsPlay = true;
    if (_pending != null) {
      _syncHold();
      _emit();
      if (_retry == null) _scheduleRetry();
      return;
    }
    final index = _state.currentIndex ?? _appIndex(_player.currentIndex) ?? 0;
    final position = _state.position;
    _holdWhileRecovering();
    await _stopPlayer();
    if (_loading || _pending != null) return;
    if (_unproven != null) {
      debugPrint(
        '[LocalTarget] the reload did not get past the failure; '
        'counting it as a failed attempt',
      );
      _attempt++;
    }
    _needsLoad(index, position, code: error.code);
  }

  void _confirmPlayback() {
    final unproven = _unproven;
    if (unproven == null || _pending != null || _loading) return;
    final index = _appIndex(_player.currentIndex);
    if (index == unproven.index &&
        _player.position < unproven.position + playbackProof) {
      return;
    }
    _unproven = null;
    _streak = null;
    _attempt = 0;
  }

  void _scheduleRetry() {
    _cancelRetry();
    if (_disposed || _pending == null || !_wantsPlay) return;
    final online = _isOnline?.call() ?? true;
    if (_lastChance && _attempt > 0) {
      _giveUp();
      return;
    }
    if (online && _attempt > _skipAfter && !_skipTrack()) return;
    final delay = _attempt == 0
        ? Duration.zero
        : online
        ? _retryDelays[(_attempt - 1).clamp(0, _retryDelays.length - 1)]
        : _offlineRetryEvery;
    debugPrint(
      '[LocalTarget] retry in ${delay.inSeconds}s after $_attempt '
      'failed attempt(s) (${online ? 'online' : 'offline'})',
    );
    _retry = Timer(delay, () {
      _retry = null;
      unawaited(_attemptLoad());
    });
  }

  bool _skipTrack() {
    final pending = _pending!;
    final next = _neighbour(pending, 1);
    _attempt = 0;
    if (next == null) {
      _giveUp();
      return false;
    }
    debugPrint('[LocalTarget] skipping track ${pending.index}, trying $next');
    _pending = (index: next, position: Duration.zero);
    _emit();
    return true;
  }

  void _giveUp() {
    debugPrint('[LocalTarget] giving up: no playable track left');
    _gaveUpAt = _lastChance ? null : _streak ?? _pending;
    _streak = null;
    _lastChance = false;
    _attempt = 0;
    _wantsPlay = false;
    _syncHold();
    _pending = null;
    _exhausted = true;
    _emit();
  }

  void _restart({bool interrupt = false}) {
    _attempt = 0;
    if (interrupt) _generation++;
    unawaited(_attemptLoad());
  }

  Future<void> _attemptLoad() async {
    final pending = _pending;
    if (_disposed || pending == null || !_wantsPlay || _loading) return;
    _cancelRetry();
    if (_tracks.isEmpty) {
      _pending = null;
      _emit();
      return;
    }
    final index = pending.index.clamp(0, _tracks.length - 1);
    _pending = (index: index, position: pending.position);
    _window = _windowAround(index);
    _lastSlot = null;
    debugPrint('[LocalTarget] retrying the queue after $_attempt failure(s)');
    final loaded = await _setSources(
      _windowSources(),
      index: _playerIndexOf(index) ?? 0,
      position: pending.position,
    );
    if (!loaded) return;
    _emit();
    if (_wantsPlay) unawaited(_fade.play());
  }

  void _cancelRetry() {
    _retry?.cancel();
    _retry = null;
  }

  int? _neighbour(_Cursor pending, int offset) {
    final next = pending.index + offset;
    return next >= 0 && next < _tracks.length ? next : null;
  }

  void _repoint(int index, Duration position, String reason) {
    debugPrint(
      '[LocalTarget] $reason while a load is pending: '
      'now index $index at ${position.inSeconds}s',
    );
    _pending = (index: index, position: position);
    _emit();
    if (_wantsPlay) _restart(interrupt: true);
  }

  void _reloadHere(String reason) {
    if (_disposed || _pending != null || _tracks.isEmpty) return;
    final index = _state.currentIndex ?? _appIndex(_player.currentIndex) ?? 0;
    final position = _seekingTo ?? _player.position;
    _cancelSeek();
    debugPrint(
      '[LocalTarget] $reason; reloading index $index '
      'at ${position.inSeconds}s',
    );
    if (_player.playing) _wantsPlay = true;
    _pending = (index: index.clamp(0, _tracks.length - 1), position: position);
    _syncHold();
    _emit();
    if (_unproven != null) {
      debugPrint(
        '[LocalTarget] the last reload did not get past the problem; '
        'counting it as a failed attempt',
      );
      _attempt++;
      _generation++;
      _scheduleRetry();
      return;
    }
    if (_wantsPlay) _restart(interrupt: true);
  }

  AudioSource _audioSource(TargetTrack track) {
    final tag = MediaItem(
      id: track.itemId,
      album: track.album,
      artist: track.artist,
      duration: track.duration > Duration.zero ? track.duration : null,
      title: track.title,
      extras: track.extras,
      artUri: track.artUri,
    );

    final uri = _onLivePort(track.uri);
    return track.isHls
        ? HlsAudioSource(uri, tag: tag)
        : playerAudioSource(
            uri,
            tag: tag,
            precise: !streamsImprecisely(track),
          );
  }

  Uri _onLivePort(Uri uri) {
    final port = _loopbackPort?.call();
    if (port == null || port == uri.port || !StreamProxyServer.serves(uri)) {
      return uri;
    }
    if (_announcedPort != port) {
      _announcedPort = port;
      debugPrint(
        '[LocalTarget] queued loopback urls move from port ${uri.port} '
        'to $port',
      );
    }
    return uri.replace(port: port);
  }

  @override
  bool streamsImprecisely(TargetTrack track) {
    if (!_darwin || track.isLocalFile || track.isHls) return false;
    return switch (normalizeAudioMimeType(track.mimeType)) {
      'audio/flac' => true,
      'audio/mpeg' => !track.transcoded,
      _ => false,
    };
  }

  @override
  bool get playingImpreciseStream =>
      _pending == null && _isImprecise(_currentSource());

  IndexedAudioSource? _currentSource() {
    final slot = _player.currentIndex;
    return slot == null ? null : _player.sequence.elementAtOrNull(slot);
  }

  bool _isImprecise(AudioSource? source) =>
      source is ProgressiveAudioSource &&
      source.options?.darwinAssetOptions?.preferPreciseDurationAndTiming ==
          false;

  AudioSource _preciseCopy(ProgressiveAudioSource source) =>
      playerAudioSource(source.uri, tag: source.tag);

  List<AudioSource> _preciseAt(
    List<AudioSource> sources,
    int index,
    Duration position,
  ) {
    if (position <= Duration.zero) return sources;
    final source = sources.elementAtOrNull(index);
    if (source is! ProgressiveAudioSource || !_isImprecise(source)) {
      return sources;
    }
    debugPrint(
      '[LocalTarget] starting an imprecise stream at ${position.inSeconds}s; '
      'loading it with precise timing',
    );
    return [...sources]..[index] = _preciseCopy(source);
  }

  @override
  Future<bool> seekWithin(
    Duration position,
    Future<TargetTrack?> replacement,
  ) async {
    final source = _currentSource();
    if (_pending != null ||
        position <= Duration.zero ||
        source is! ProgressiveAudioSource ||
        !_isImprecise(source)) {
      await seek(position);
      return false;
    }
    return _seekByReplacing(source, position, replacement);
  }

  Future<bool> _seekByReplacing(
    ProgressiveAudioSource source,
    Duration position,
    Future<TargetTrack?> replacement,
  ) async {
    final token = _seekToken = Object();
    if (_seekingTo == null) _resumeAfterSeek = _player.playing;
    _seekingTo = position;
    debugPrint(
      '[LocalTarget] seek to ${position.inSeconds}s on an imprecise stream; '
      'waiting for an exact copy',
    );
    _emit();
    if (_player.playing) await _player.pause();

    TargetTrack? track;
    try {
      track = await replacement;
    } on Object catch (error) {
      debugPrint('[LocalTarget] no exact copy for the seek: $error');
    }
    if (!identical(_seekToken, token)) return false;

    var replaced = false;
    await _serial(() async {
      if (!identical(_seekToken, token)) return;
      final slot = _player.sequence.indexOf(source);
      if (slot < 0) {
        debugPrint('[LocalTarget] the seek lost its track; leaving it');
        return;
      }
      debugPrint(
        track != null
            ? '[LocalTarget] seeking in the cached file'
            : '[LocalTarget] reloading the stream with precise timing',
      );
      final index = _appIndex(slot);
      if (track != null && index != null) _tracks[index] = track;
      await _replaceCurrent(
        slot,
        track != null ? _audioSource(track) : _preciseCopy(source),
        position,
      );
      replaced = track != null;
    }, holdIndex: true);
    if (!identical(_seekToken, token)) return replaced;
    final resume = _cancelSeek();
    _emit();
    if (resume) await _fade.play();
    return replaced;
  }

  Future<void> _replaceCurrent(
    int slot,
    AudioSource next,
    Duration position,
  ) async {
    await _player.insertAudioSource(slot + 1, next);
    await _player.seek(position, index: slot + 1);
    await _player.removeAudioSourceAt(slot);
    _lastSlot = _player.currentIndex;
  }

  bool _cancelSeek() {
    final resume = _seekingTo != null && _resumeAfterSeek;
    _seekToken = null;
    _seekingTo = null;
    _resumeAfterSeek = false;
    return resume;
  }

  @override
  Future<void> play() async {
    final check = _beforePlay;
    if (check != null) {
      final request = _playRequest = Object();
      await check().timeout(beforePlayTimeout).catchError((Object _) {});
      if (!identical(_playRequest, request)) return;
      _playRequest = null;
    }
    _wantsPlay = true;
    _exhausted = false;
    _gaveUpAt = null;
    debugPrint(
      '[LocalTarget] play (pending=${_pending != null}, '
      'player ${_player.playerState})',
    );
    if (_pending != null) {
      _syncHold();
      await _attemptLoad();
      return;
    }
    if (_seekingTo != null) {
      _resumeAfterSeek = true;
      _emit();
      return;
    }
    final playerState = _player.playerState;
    if (playerState.playing &&
        playerState.processingState == ProcessingState.idle) {
      debugPrint(
        '[LocalTarget] the player claims to be playing with nothing loaded; '
        'clearing that before play',
      );
      await _player.pause();
    }
    await _fade.play();
  }

  @override
  Future<void> pause() async {
    debugPrint('[LocalTarget] pause (pending=${_pending != null})');
    _playRequest = null;
    _wantsPlay = false;
    _gaveUpAt = null;
    _cancelRetry();
    _syncHold();
    if (_seekingTo != null) {
      _resumeAfterSeek = false;
      _emit();
    }
    if (_pending != null) _emit();
    await _fade.pause();
  }

  @override
  Future<void> stop() async {
    debugPrint('[LocalTarget] stop (pending=${_pending != null})');
    _playRequest = null;
    _wantsPlay = false;
    _gaveUpAt = null;
    _streak = null;
    _generation++;
    _cancelRetry();
    _cancelSeek();
    _syncHold();
    _pending = null;
    _unproven = null;
    await _fade.stop();
  }

  @override
  Future<void> seek(Duration position) async {
    final pending = _pending;
    if (pending != null) {
      _repoint(pending.index, position, 'seek');
      return;
    }
    final source = _currentSource();
    if (position > Duration.zero &&
        source is ProgressiveAudioSource &&
        _isImprecise(source)) {
      await _seekByReplacing(source, position, Future.value());
      return;
    }
    final resume = _cancelSeek();
    await _player.seek(position);
    if (resume) await _fade.play();
  }

  @override
  Future<void> skipTo(int index) async {
    if (_pending != null) {
      _repoint(index, Duration.zero, 'skipTo');
      return;
    }
    if (_cancelSeek()) unawaited(_fade.play());
    await _serial(() async {
      final slot = _playerIndexOf(index);
      if (slot == null) {
        await _rewindowNow(index, Duration.zero);
        return;
      }
      await _player.seek(Duration.zero, index: slot).timeout(_editTimeout);
    }, bounded: false);
  }

  @override
  Future<void> seekToNext() async {
    final pending = _pending;
    if (pending != null) {
      final next = _neighbour(pending, 1);
      if (next != null) _repoint(next, Duration.zero, 'next');
      return;
    }
    if (_cancelSeek()) unawaited(_fade.play());
    await _serial(() async {
      await _slide();
      await _player.seekToNext();
    }, holdIndex: true);
  }

  @override
  Future<void> seekToPrevious() async {
    final pending = _pending;
    if (pending != null) {
      final previous = _neighbour(pending, -1);
      final restart =
          previous == null || pending.position > const Duration(seconds: 3);
      _repoint(
        restart ? pending.index : previous,
        Duration.zero,
        'previous',
      );
      return;
    }
    if (_cancelSeek()) unawaited(_fade.play());
    await _serial(
      () async {
        if (_wrapped &&
            _player.currentIndex == 0 &&
            _player.position <= const Duration(seconds: 3)) {
          await _rewindowNow(_tracks.length - 2, Duration.zero);
          if (!_player.playing) await _fade.play();
          return;
        }
        await _slide().timeout(_editTimeout);
        await _player.smartSeekToPrevious().timeout(_editTimeout);
      },
      holdIndex: true,
      bounded: false,
    );
  }

  @override
  Future<void> move(int from, int to) => _serial(() async {
    if (from < 0 || from >= _tracks.length || to < 0 || to >= _tracks.length) {
      debugPrint('[LocalTarget] move $from → $to is outside the queue');
      return;
    }
    if (from == to) return;
    final wrapped = _wrapped;
    final window = _window;
    final fromSlot = window.indexOf(from);
    final toSlot = window.indexOf(to);
    _tracks.insert(to, _tracks.removeAt(from));
    for (var slot = 0; slot < window.length; slot++) {
      final index = window[slot];
      if (index == from) {
        window[slot] = to;
      } else if (from < index && index <= to) {
        window[slot] = index - 1;
      } else if (to <= index && index < from) {
        window[slot] = index + 1;
      }
    }
    if (!wrapped) window.sort();
    _shiftCursor((index) {
      if (index == from) return to;
      if (from < index && index <= to) return index - 1;
      if (to <= index && index < from) return index + 1;
      return index;
    });
    if (!_editsPlayer(wrapped: wrapped)) return;
    if (fromSlot >= 0 && toSlot >= 0) {
      await _player.moveAudioSource(fromSlot, toSlot);
    } else if (fromSlot >= 0 || toSlot >= 0) {
      await _rebuildAroundCurrent();
      return;
    }
    await _checkStep();
  }, holdIndex: true);

  @override
  Future<void> remove(int index) => _serial(() async {
    if (index < 0 || index >= _tracks.length) {
      debugPrint('[LocalTarget] remove $index is outside the queue');
      return;
    }
    _tracks.removeAt(index);
    final window = _window;
    final slot = window.indexOf(index);
    if (slot >= 0) window.removeAt(slot);
    for (var i = 0; i < window.length; i++) {
      if (window[i] > index) window[i] = window[i] - 1;
    }
    if (_tracks.isEmpty) {
      _pending = null;
      _streak = null;
    } else {
      _shiftCursor(
        (pending) => (pending > index ? pending - 1 : pending).clamp(
          0,
          _tracks.length - 1,
        ),
      );
    }
    if (!_editsPlayer()) return;
    if (slot >= 0) await _player.removeAudioSourceAt(slot);
    await _checkStep();
  }, holdIndex: true);

  @override
  Future<void> insert(
    int index,
    TargetTrack track, {
    bool playNext = false,
  }) => insertAll(index, [track], playNext: playNext);

  @override
  Future<void> insertAll(
    int index,
    List<TargetTrack> tracks, {
    bool playNext = false,
  }) {
    if (tracks.isEmpty) return Future<void>.value();
    return _serial(() async {
      if (index < 0 || index > _tracks.length) {
        debugPrint('[LocalTarget] insert at $index is outside the queue');
        return;
      }
      final count = tracks.length;
      final wrapped = _wrapped;
      final window = _window;
      final inside =
          window.isNotEmpty &&
          index >= window.first &&
          index <= window.last + 1;
      _tracks.insertAll(index, tracks);
      for (var i = 0; i < window.length; i++) {
        if (window[i] >= index) window[i] = window[i] + count;
      }
      _shiftCursor((pending) => pending >= index ? pending + count : pending);
      if (wrapped) {
        _editsPlayer(wrapped: true);
        return;
      }
      if (!inside) return;
      final slot = index - window.first;
      window.insertAll(slot, [for (var i = 0; i < count; i++) index + i]);
      if (!_editsPlayer()) return;
      await _player.insertAudioSources(slot, [
        for (final track in tracks) _audioSource(track),
      ]);
      await _checkStep();
    }, holdIndex: true);
  }

  @override
  Future<void> replaceAroundCurrent(
    int currentIndex,
    List<TargetTrack> upcoming,
  ) => _serial(() async {
    final current = _tracks.elementAtOrNull(currentIndex);
    if (current == null) {
      debugPrint(
        '[LocalTarget] replacing around $currentIndex, which the queue '
        'does not have',
      );
      return;
    }
    _tracks
      ..clear()
      ..add(current)
      ..addAll(upcoming);
    _shiftCursor((_) => 0);
    if (!_editsPlayer()) {
      _window = _windowAround(0);
      return;
    }
    await _rebuildAroundCurrent(appIndex: 0);
  }, holdIndex: true);

  @override
  Future<void> reorder(
    List<TargetTrack> tracks, {
    required List<int> order,
    required int currentIndex,
  }) => _serial(() async {
    if (order.length != _tracks.length) {
      debugPrint(
        '[LocalTarget] reorder of ${order.length} for a queue of '
        '${_tracks.length}; taking the new order as given',
      );
    }
    _tracks
      ..clear()
      ..addAll(tracks);
    _shiftCursor((_) => currentIndex.clamp(0, max(0, tracks.length - 1)));
    if (!_editsPlayer()) {
      _window = _windowAround(currentIndex);
      return;
    }
    await _rebuildAroundCurrent(appIndex: currentIndex);
  }, holdIndex: true);

  @override
  Future<void> replace(int index, TargetTrack track) => _serial(() async {
    if (index < 0 || index >= _tracks.length) {
      debugPrint('[LocalTarget] replace $index is outside the queue');
      return;
    }
    _tracks[index] = track;
    final pending = _pending;
    if (pending != null) {
      if (pending.index == index) _restart(interrupt: true);
      return;
    }
    if (!_editsPlayer()) return;
    final slot = _playerIndexOf(index);
    if (slot == null) return;
    await _player.removeAudioSourceAt(slot);
    await _player.insertAudioSource(slot, _audioSource(track));
    await _checkStep();
  });

  bool _editsPlayer({bool wrapped = false}) {
    if (_pending != null) return false;
    if (_loading) {
      _changedDuringLoad = true;
      return false;
    }
    if (wrapped) {
      _reloadHere('the queue changed while it wrapped around');
      return false;
    }
    return true;
  }

  void _shiftCursor(int Function(int index) shift) {
    final pending = _pending;
    if (pending != null) {
      _pending = (index: shift(pending.index), position: pending.position);
    }
    final current = _state.currentIndex;
    if (current != null && _tracks.isNotEmpty) {
      _state = _state.copyWith(currentIndex: shift(current));
    }
  }

  bool _inStep() {
    final sequence = _player.sequence;
    if (sequence.length != _window.length) return false;
    for (var slot = 0; slot < sequence.length; slot++) {
      final tag = sequence[slot].tag;
      final index = _window[slot];
      if (index >= _tracks.length) return false;
      if (tag is! MediaItem || tag.id != _tracks[index].itemId) return false;
    }
    return true;
  }

  Future<void> _checkStep() async {
    if (_disposed || !_healthy || _window.isEmpty) return;
    if (_inStep()) return;
    _reloadHere('the player queue no longer matches the app queue');
  }

  @override
  Future<void> setVolume(double level) => _fade.setLevel(level);

  @override
  Future<double?> currentVolume() async => _fade.level;

  @override
  Future<void> dispose() async {
    _disposed = true;
    _idleStop?.cancel();
    _stallCheck?.cancel();
    _cancelRetry();
    await _onlineSubscription?.cancel();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _failures.close();
    await _controller.close();
  }

  void _scheduleIdleStop(PlayerState playerState) {
    final after = _idleStopAfter;
    if (after == null) return;
    final paused =
        !playerState.playing &&
        playerState.processingState != ProcessingState.idle &&
        playerState.processingState != ProcessingState.completed;
    if (!paused) {
      _idleStop?.cancel();
      _idleStop = null;
      return;
    }
    _idleStop ??= Timer(after, () {
      _idleStop = null;
      if (_player.playing) return;
      debugPrint(
        '[LocalTarget] paused for ${after.inMinutes} min; stopping the player',
      );
      unawaited(_player.stop());
    });
  }

  void _watchForStall(PlayerState playerState) {
    final waiting =
        playerState.playing &&
        (playerState.processingState == ProcessingState.buffering ||
            playerState.processingState == ProcessingState.loading);
    if (!waiting) {
      _stallCheck?.cancel();
      _stallCheck = null;
      _stallMark = null;
      return;
    }
    _stallCheck ??= Timer.periodic(_stallTimeout ~/ 4, (_) => _checkStall());
  }

  void _checkStall() {
    if (_disposed || !_healthy || _seekingTo != null) {
      _stallMark = null;
      return;
    }
    final position = _player.position;
    final buffered = _player.bufferedPosition;
    final mark = _stallMark;
    if (mark == null ||
        mark.position != position ||
        mark.buffered != buffered) {
      _stallMark = (
        position: position,
        buffered: buffered,
        since: DateTime.now(),
      );
      return;
    }
    if (DateTime.now().difference(mark.since) < _stallTimeout) return;
    _stallMark = null;
    _stallCheck?.cancel();
    _stallCheck = null;
    _reloadHere(
      'stalled for ${_stallTimeout.inSeconds}s at '
      '${position.inSeconds}s with nothing buffered',
    );
  }

  String _originOf(TargetTrack? track) {
    final uri = track?.uri;
    if (uri == null) return 'nothing';
    if (track!.isLocalFile) return 'a local file';
    final location = track.location;
    if (location != null) return 'the server (${location.path})';
    return uri.host.isEmpty ? uri.scheme : uri.host;
  }

  void _onPosition() {
    if (_player.playing &&
        _sincePositionEmit.isRunning &&
        _sincePositionEmit.elapsed < positionInterval) {
      return;
    }
    _emit();
  }

  void _emitRemapped() {
    if (!_disposed) _emit();
  }

  void _emit() {
    if (_controller.isClosed) return;
    _sincePositionEmit
      ..reset()
      ..start();
    final playerState = _player.playerState;
    final pending = _pending;
    _state = pending != null
        ? TargetPlaybackState(
            status: _wantsPlay
                ? PlaybackStatus.buffering
                : PlaybackStatus.paused,
            position: pending.position,
            currentIndex: pending.index,
          )
        : _seekingTo != null
        ? TargetPlaybackState(
            status: _resumeAfterSeek
                ? PlaybackStatus.buffering
                : PlaybackStatus.paused,
            position: _seekingTo!,
            currentIndex: _state.currentIndex,
            duration: _player.duration,
          )
        : TargetPlaybackState(
            status: _statusOf(playerState),
            position: _player.position,
            currentIndex: _holdIndex
                ? _state.currentIndex
                : _appIndex(_player.currentIndex),
            duration: _player.duration,
            bufferedPosition: _player.bufferedPosition,
            completed: playerState.processingState == ProcessingState.completed,
          );
    _applyGain();
    _controller.add(_state);
  }

  int? _appIndex(int? slot) {
    if (slot == null) return null;
    final window = _window;
    return slot >= 0 && slot < window.length ? window[slot] : null;
  }

  int? _playerIndexOf(int index) {
    final slot = _window.indexOf(index);
    return slot < 0 ? null : slot;
  }

  bool get _wholeQueue => _tracks.length <= queueWindowThreshold;

  bool get _wrapped => _window.length > 1 && _window.first > _window.last;

  void _onLoopMode(LoopMode mode) {
    if (_disposed || _wholeQueue || !_healthy || _window.isEmpty) return;
    if (mode == LoopMode.all) {
      if (!_wrapped) unawaited(_serial(_slide, holdIndex: true));
      return;
    }
    if (_wrapped) unawaited(_serial(_unwrapTail, holdIndex: true));
  }

  Future<void> _unwrapTail() async {
    final window = _window;
    if (!_wrapped || !_healthy) return;
    if (_player.currentIndex != 0) {
      _reloadHere('repeat turned off while the queue wrapped around');
      return;
    }
    final end = window.length;
    window.removeRange(1, end);
    await _player.removeAudioSourceRange(1, end);
    await _checkStep();
  }

  List<int> _windowAround(int index) {
    final length = _tracks.length;
    if (length == 0) return [];
    if (_wholeQueue) return [for (var i = 0; i < length; i++) i];
    final at = index.clamp(0, length - 1);
    final start = (at - queueWindowBehind).clamp(0, length);
    final end = (at + queueWindowAhead + 1).clamp(0, length);
    return [for (var i = start; i < end; i++) i];
  }

  List<AudioSource> _windowSources() => [
    for (final index in _window) _audioSource(_tracks[index]),
  ];

  Future<void> _serial(
    Future<void> Function() action, {
    bool holdIndex = false,
    bool bounded = true,
  }) {
    final run = _windowOps.then((_) async {
      if (_disposed) return;
      if (holdIndex) _holdIndex = true;
      try {
        final work = action();
        await (bounded ? work.timeout(_editTimeout) : work);
      } on TimeoutException {
        debugPrint(
          '[LocalTarget] a queue update gave no answer in '
          '${_editTimeout.inSeconds}s',
        );
        _reloadHere('a queue update hung');
      } on Object catch (error) {
        debugPrint('[LocalTarget] a queue update failed: $error');
        _reloadHere('a queue update failed');
      } finally {
        if (holdIndex) {
          _holdIndex = false;
          _emitRemapped();
        }
      }
    });
    _windowOps = run;
    return run;
  }

  void _onIndexChanged(int? slot) {
    final window = _window;
    final previous = _lastSlot;
    _lastSlot = slot;
    if (slot == null || window.isEmpty || !_healthy) return;
    if (slot == 0 &&
        previous == window.length - 1 &&
        window.first > 0 &&
        window.length < _tracks.length &&
        _player.loopMode == LoopMode.all) {
      unawaited(
        _serial(() => _rewindowNow(0, Duration.zero), bounded: false),
      );
      return;
    }
    unawaited(_serial(_slide, holdIndex: true));
  }

  Future<void> _rewindowNow(int index, Duration position) async {
    if (_tracks.isEmpty) return;
    final wantsPlay = _player.playing;
    _window = _windowAround(index);
    _lastSlot = null;
    debugPrint('[LocalTarget] moving the queue window to index $index');
    final loaded = await _setSources(
      _windowSources(),
      index: _playerIndexOf(index) ?? 0,
      position: position,
    );
    if (loaded && wantsPlay) unawaited(_fade.play());
  }

  Future<void> _slide() async {
    final window = _window;
    if (_disposed || !_healthy || window.isEmpty) return;
    var slot = _player.currentIndex;
    if (slot == null || slot >= window.length) return;
    final length = _tracks.length;

    if (_wholeQueue) {
      final tail = [for (var i = window.last + 1; i < length; i++) i];
      if (tail.isNotEmpty) {
        window.addAll(tail);
        await _player.addAudioSources([
          for (final index in tail) _audioSource(_tracks[index]),
        ]);
      }
      final head = [for (var i = 0; i < window.first; i++) i];
      if (head.isNotEmpty) {
        window.insertAll(0, head);
        await _player.insertAudioSources(0, [
          for (final index in head) _audioSource(_tracks[index]),
        ]);
      }
      await _checkStep();
      return;
    }

    if (_wrapped) {
      if (slot == 0) {
        await _checkStep();
        return;
      }
      window.removeAt(0);
      await _removeHead(1, current: slot);
      slot -= 1;
    }

    if (_player.loopMode == LoopMode.all &&
        slot == window.length - 1 &&
        window[slot] == length - 1 &&
        window.first > 0) {
      final head = [
        for (var i = 0; i < min(queueWindowAhead, length - 1); i++) i,
      ];
      debugPrint(
        '[LocalTarget] last track of the queue with repeat on; '
        'queueing the first ${head.length} after it',
      );
      window
        ..removeRange(0, slot)
        ..addAll(head);
      await _removeHead(slot, current: slot);
      await _player.addAudioSources([
        for (final index in head) _audioSource(_tracks[index]),
      ]);
      await _checkStep();
      return;
    }

    final ahead = window.length - 1 - slot;
    if (ahead < queueWindowMargin && window.last + 1 < length) {
      final next = [
        for (
          var i = window.last + 1;
          i < length && i <= window.last + queueWindowAhead - ahead;
          i++
        )
          i,
      ];
      window.addAll(next);
      await _player.addAudioSources([
        for (final index in next) _audioSource(_tracks[index]),
      ]);
    }

    if (slot < queueWindowMargin && window.first > 0) {
      final first = (window.first - (queueWindowBehind - slot)).clamp(
        0,
        window.first,
      );
      final previous = [for (var i = first; i < window.first; i++) i];
      window.insertAll(0, previous);
      await _player.insertAudioSources(0, [
        for (final index in previous) _audioSource(_tracks[index]),
      ]);
      slot += previous.length;
    }

    final drop = slot - queueWindowBehind;
    if (drop > queueWindowMargin) {
      window.removeRange(0, drop);
      await _removeHead(drop, current: slot);
      slot -= drop;
    }

    final excess = window.length - 1 - slot - queueWindowAhead;
    if (excess > queueWindowMargin) {
      final end = window.length;
      window.removeRange(end - excess, end);
      await _player.removeAudioSourceRange(end - excess, end);
    }
    await _checkStep();
  }

  Future<void> _removeHead(int count, {required int current}) async {
    var remaining = count;
    var slot = current;
    while (remaining > 0) {
      var chunk = slot ~/ 2;
      if (chunk < 1) chunk = 1;
      if (chunk > remaining) chunk = remaining;
      await _player.removeAudioSourceRange(0, chunk);
      slot -= chunk;
      remaining -= chunk;
    }
  }

  Future<void> _rebuildAroundCurrent({int? appIndex}) async {
    final window = _window;
    final slot = _player.currentIndex;
    final length = _player.sequence.length;
    if (slot == null || slot >= length || slot >= window.length) {
      _window = _windowAround(appIndex ?? 0);
      _pending = (index: appIndex ?? 0, position: Duration.zero);
      _syncHold();
      _emit();
      if (_wantsPlay || _player.playing) {
        _wantsPlay = true;
        _restart(interrupt: true);
      }
      return;
    }
    final current = appIndex ?? window[slot];
    final next = _windowAround(current);
    final at = next.indexOf(current);
    final before = next.sublist(0, at);
    final after = next.sublist(at + 1);
    _window = next;
    _lastSlot = before.length;
    if (slot + 1 < length) {
      await _player.removeAudioSourceRange(slot + 1, length);
    }
    await _removeHead(slot, current: slot);
    if (before.isNotEmpty) {
      await _player.insertAudioSources(0, [
        for (final index in before) _audioSource(_tracks[index]),
      ]);
    }
    if (after.isNotEmpty) {
      await _player.addAudioSources([
        for (final index in after) _audioSource(_tracks[index]),
      ]);
    }
    await _checkStep();
  }

  PlaybackStatus _statusOf(PlayerState playerState) {
    if (_exhausted) return PlaybackStatus.error;
    if (playerState.playing) {
      return playerState.processingState == ProcessingState.idle
          ? PlaybackStatus.buffering
          : PlaybackStatus.playing;
    }
    return switch (playerState.processingState) {
      ProcessingState.idle => PlaybackStatus.stopped,
      ProcessingState.loading ||
      ProcessingState.buffering => PlaybackStatus.buffering,
      ProcessingState.ready => PlaybackStatus.paused,
      ProcessingState.completed => PlaybackStatus.stopped,
    };
  }
}

AudioSource playerAudioSource(
  Uri uri, {
  required Object? tag,
  bool precise = true,
}) => ProgressiveAudioSource(
  uri,
  tag: tag,
  options: ProgressiveAudioSourceOptions(
    darwinAssetOptions: DarwinAssetOptions(
      preferPreciseDurationAndTiming: precise,
    ),
  ),
);
