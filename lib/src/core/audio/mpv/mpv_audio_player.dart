import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart';

class MpvAudioPlayer extends AudioPlayerPlatform {
  MpvAudioPlayer._(
    super.id,
    this._player,
    this._waitingDriver,
    VoidCallback? onOutputOpened,
  ) {
    final stream = _player.stream;
    _subscriptions = [
      stream.playlist.listen(_onPlaylist),
      stream.playbackState.listen((_) => _onLifecycle()),
      stream.buffering.listen((_) => _onLifecycle()),
      stream.duration.listen((duration) {
        if (!_opened) return;
        _duration = duration > Duration.zero ? duration : null;
        if (_loaded && _duration != null && _loading != null) {
          _finishLoad();
        } else {
          _emit();
        }
      }),
      stream.position.listen(_onPosition),
      stream.buffer.listen((buffered) {
        if (!_opened) return;
        _buffered = buffered;
        _emitSparsely();
      }),
      stream.seekCompleted.listen((_) => _onSeekCompleted()),
      stream.endFile.listen((event) => _lastEnded = event.media),
      stream.error.listen(_onError),
      stream.networkWait.listen((_) => _failHopelessWait()),
      if (onOutputOpened != null)
        stream.audioOutParams.listen((_) {
          if (_waitingDriver == null) onOutputOpened();
        }),
      stream.log.listen(
        (entry) => debugPrint('[mpv] ${entry.prefix}: ${entry.text}'),
      ),
    ];
  }

  static Future<MpvAudioPlayer> create(
    String id, {
    String? audioDriver,
    bool opensOutputOnPlay = false,
    VoidCallback? onOutputOpened,
  }) async {
    final player = Player(
      configuration: const PlayerConfiguration(resumePlayback: false),
    );
    if (opensOutputOnPlay) {
      await player.setAudioDriver(_silentDriver);
    } else if (audioDriver != null) {
      await player.setAudioDriver(audioDriver);
    }
    await player.setNetworkRecovery(
      const NetworkRecovery(giveUpAfter: _giveUpAfter),
    );
    await player.setPrefetchPlaylist(true);
    return MpvAudioPlayer._(
      id,
      player,
      opensOutputOnPlay ? audioDriver ?? _anyDriver : null,
      onOutputOpened,
    );
  }

  static const _giveUpAfter = Duration(seconds: 10);
  static const _durationPatience = Duration(milliseconds: 500);
  static const _emitInterval = Duration(milliseconds: 250);
  static const _silentDriver = 'null';
  static const _anyDriver = 'auto';
  static const _errorCode = '1';
  static const _entryKey = 'entry';
  static var _nextEntry = 0;

  final Player _player;
  String? _waitingDriver;
  late final List<StreamSubscription<Object?>> _subscriptions;
  final _events = StreamController<PlaybackEventMessage>.broadcast();
  final _sinceEmit = Stopwatch()..start();

  Completer<Duration?>? _loading;
  Timer? _durationWait;
  var _generation = 0;
  var _opened = false;
  var _loaded = false;
  var _playing = false;
  var _index = 0;
  Object? _entry;
  Duration _position = Duration.zero;
  Duration _buffered = Duration.zero;
  Duration? _duration;
  Duration? _pendingSeek;
  Duration? _seekTarget;
  Media? _lastEnded;
  String? _errorMessage;

  @override
  Stream<PlaybackEventMessage> get playbackEventMessageStream => _events.stream;

  @override
  Stream<PlayerDataMessage> get playerDataMessageStream => const Stream.empty();

  ProcessingStateMessage get _processingState {
    if (_errorMessage != null) return ProcessingStateMessage.idle;
    if (_loading != null) return ProcessingStateMessage.loading;
    if (!_opened) return ProcessingStateMessage.idle;
    if (!_loaded || _seekTarget != null) {
      return ProcessingStateMessage.buffering;
    }
    return switch (_player.state.playbackState) {
      MpvPlaybackState.completed => ProcessingStateMessage.completed,
      MpvPlaybackState.loading ||
      MpvPlaybackState.buffering => ProcessingStateMessage.buffering,
      _ => ProcessingStateMessage.ready,
    };
  }

  void _emit() {
    if (_events.isClosed) return;
    _sinceEmit.reset();
    _events.add(
      PlaybackEventMessage(
        processingState: _processingState,
        updateTime: DateTime.now(),
        updatePosition: _position,
        bufferedPosition: _buffered,
        duration: _duration,
        icyMetadata: null,
        currentIndex: _index,
        androidAudioSessionId: null,
        errorCode: _errorMessage == null ? null : int.parse(_errorCode),
        errorMessage: _errorMessage,
      ),
    );
  }

  void _emitSparsely() {
    if (_sinceEmit.elapsed >= _emitInterval) _emit();
  }

  @override
  Future<LoadResponse> load(LoadRequest request) async {
    final generation = ++_generation;
    _interruptLoad();
    final loading = _loading = Completer<Duration?>();
    unawaited(loading.future.then((_) {}, onError: (_) {}));
    final initial = request.initialPosition ?? Duration.zero;
    _opened = false;
    _loaded = false;
    _errorMessage = null;
    _lastEnded = null;
    _duration = null;
    _buffered = Duration.zero;
    _seekTarget = null;
    _position = initial;
    _pendingSeek = initial > Duration.zero ? initial : null;
    _index = request.initialIndex ?? 0;
    _emit();

    final message = request.audioSourceMessage;
    final medias = [
      if (message is ConcatenatingAudioSourceMessage)
        for (final child in message.children) _media(child)
      else
        _media(message),
    ];
    if (medias.isEmpty) {
      await _player.stop();
      if (generation == _generation) _finishLoad();
      return LoadResponse(duration: null);
    }
    _entry = medias[_index].extras?[_entryKey];
    await _player.openAll(
      medias,
      index: _index,
      play: _playing && _pendingSeek == null,
    );
    if (generation == _generation && _errorMessage == null) {
      _opened = true;
      _onLifecycle();
    }
    return LoadResponse(duration: await loading.future);
  }

  void _interruptLoad() {
    _durationWait?.cancel();
    final loading = _loading;
    _loading = null;
    loading?.completeError(
      PlatformException(code: 'abort', message: 'Loading interrupted'),
    );
  }

  void _finishLoad() {
    _durationWait?.cancel();
    final loading = _loading;
    _loading = null;
    _emit();
    loading?.complete(_duration);
  }

  void _onLifecycle() {
    if (!_opened || _failHopelessWait()) return;
    final state = _player.state;
    if (!_loaded &&
        !state.network.buffering &&
        state.file.path.isNotEmpty &&
        _entryOf(state.playback.playlist.current) == _entry) {
      _loaded = true;
      final duration = state.playback.duration;
      _duration = duration > Duration.zero ? duration : null;
      final pending = _pendingSeek;
      _pendingSeek = null;
      if (pending != null) unawaited(_seekAndResume(pending));
      if (_duration == null && _loading != null) {
        final generation = _generation;
        _durationWait = Timer(_durationPatience, () {
          if (generation == _generation) _finishLoad();
        });
      } else {
        _finishLoad();
      }
      return;
    }
    _emit();
  }

  void _onPlaylist(Playlist playlist) {
    final entry = _entryOf(playlist.current);
    if (!_opened || entry == null) return;
    if (!_loaded && entry != _entry) return;
    _index = playlist.index;
    if (entry != _entry) {
      _entry = entry;
      _position = Duration.zero;
      _buffered = Duration.zero;
      _duration = null;
      _seekTarget = null;
    }
    _onLifecycle();
  }

  void _onPosition(Duration position) {
    if (!_opened || !_loaded || _seekTarget != null) return;
    _position = position;
    _emitSparsely();
  }

  void _onSeekCompleted() {
    if (!_opened || !_loaded || _seekTarget == null) return;
    _seekTarget = null;
    _emit();
  }

  void _onError(PlayerError error) {
    switch (error) {
      case EndFileError():
        _fail(error.message);
      case NetworkError(givenUp: true):
        _fail(error.message, index: _index);
      case NetworkError() || LogError():
        debugPrint('[mpv] ${error.message}');
    }
  }

  bool _failHopelessWait() {
    final state = _player.state;
    final wait = state.network.wait;
    if (wait.phase != NetworkWaitPhase.waiting ||
        _entryOf(state.playback.playlist.current) != _entry) {
      return false;
    }
    final refused = wait.cause == NetworkCause.blocked;
    if (!refused && (_playing || _loaded)) return false;
    _fail(
      refused ? 'The request was refused' : 'The song could not be opened',
      index: _index,
    );
    return true;
  }

  void _fail(String message, {int? index}) {
    if (_errorMessage != null || (!_opened && _loading == null)) return;
    final failed = _entryOf(_lastEnded);
    final at =
        index ??
        _player.state.playback.playlist.items.indexWhere(
          (media) => failed != null && _entryOf(media) == failed,
        );
    if (at >= 0) _index = at;
    _opened = false;
    _loaded = false;
    _errorMessage = message;
    _durationWait?.cancel();
    final loading = _loading;
    _loading = null;
    _emit();
    loading?.completeError(
      PlatformException(
        code: _errorCode,
        message: message,
        details: {'index': _index},
      ),
    );
    unawaited(_player.stop());
  }

  Future<void> _openOutput() async {
    final driver = _waitingDriver;
    if (driver == null) return;
    _waitingDriver = null;
    await _player.setAudioDriver(driver);
  }

  @override
  Future<PlayResponse> play(PlayRequest request) async {
    _playing = true;
    await _openOutput();
    if (!_playing) return PlayResponse();
    if (_opened && _pendingSeek == null) await _player.play();
    return PlayResponse();
  }

  @override
  Future<PauseResponse> pause(PauseRequest request) async {
    _playing = false;
    if (_opened || _loading != null) await _player.pause();
    return PauseResponse();
  }

  @override
  Future<SeekResponse> seek(SeekRequest request) async {
    final position = request.position ?? Duration.zero;
    final index = request.index;
    if (index != null && index != _index) {
      await _jump(index, position);
    } else if (_opened && _loaded) {
      await _seekAndResume(position);
    } else {
      _position = position;
      _pendingSeek = position;
      _emit();
    }
    return SeekResponse();
  }

  Future<void> _jump(int index, Duration position) async {
    if (!_opened) return;
    final items = _player.state.playback.playlist.items;
    if (index >= items.length) return;
    _index = index;
    _entry = _entryOf(items[index]);
    _loaded = false;
    _duration = null;
    _buffered = Duration.zero;
    _seekTarget = null;
    _position = position;
    _pendingSeek = position > Duration.zero ? position : null;
    _emit();
    await Future.wait([
      _player.jump(index),
      if (!_playing || _pendingSeek != null) _player.pause(),
    ]);
    _onLifecycle();
  }

  Future<void> _seekAndResume(Duration position) async {
    _position = position;
    _seekTarget = position;
    _emit();
    try {
      await _player.seek(position, exact: true);
      if (_playing) await _player.play();
    } on PlayerException catch (error) {
      debugPrint('[mpv] seek failed: $error');
      _seekTarget = null;
      _emit();
    }
  }

  @override
  Future<SetVolumeResponse> setVolume(SetVolumeRequest request) async {
    await _player.setVolume(request.volume * 100);
    return SetVolumeResponse();
  }

  @override
  Future<SetSpeedResponse> setSpeed(SetSpeedRequest request) async {
    await _player.setRate(request.speed);
    return SetSpeedResponse();
  }

  @override
  Future<SetPitchResponse> setPitch(SetPitchRequest request) async {
    await _player.setPitch(request.pitch);
    return SetPitchResponse();
  }

  @override
  Future<SetLoopModeResponse> setLoopMode(SetLoopModeRequest request) async {
    await _player.setLoop(switch (request.loopMode) {
      LoopModeMessage.off => Loop.off,
      LoopModeMessage.one => Loop.file,
      LoopModeMessage.all => Loop.playlist,
    });
    return SetLoopModeResponse();
  }

  @override
  Future<SetShuffleModeResponse> setShuffleMode(
    SetShuffleModeRequest request,
  ) async => SetShuffleModeResponse();

  @override
  Future<SetShuffleOrderResponse> setShuffleOrder(
    SetShuffleOrderRequest request,
  ) async => SetShuffleOrderResponse();

  @override
  Future<ConcatenatingInsertAllResponse> concatenatingInsertAll(
    ConcatenatingInsertAllRequest request,
  ) async {
    for (final (offset, child) in request.children.indexed) {
      await _player.insert(request.index + offset, _media(child));
    }
    return ConcatenatingInsertAllResponse();
  }

  @override
  Future<ConcatenatingRemoveRangeResponse> concatenatingRemoveRange(
    ConcatenatingRemoveRangeRequest request,
  ) async {
    for (var i = request.endIndex - 1; i >= request.startIndex; i--) {
      await _player.remove(i);
    }
    return ConcatenatingRemoveRangeResponse();
  }

  @override
  Future<ConcatenatingMoveResponse> concatenatingMove(
    ConcatenatingMoveRequest request,
  ) async {
    final from = request.currentIndex;
    final to = request.newIndex;
    await _player.move(from, to > from ? to + 1 : to);
    return ConcatenatingMoveResponse();
  }

  Future<void> release() async {
    _generation++;
    _opened = false;
    _interruptLoad();
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _player.dispose();
    await _events.close();
  }

  static Object? _entryOf(Media? media) => media?.extras?[_entryKey];

  static Media _media(AudioSourceMessage source) {
    if (source is! UriAudioSourceMessage) {
      throw UnsupportedError('${source.runtimeType} is not supported by mpv');
    }
    final Object? tag = source.tag;
    return Media(
      source.uri,
      httpHeaders: source.headers,
      extras: {_entryKey: _nextEntry++},
      waveformDurationHint: tag is MediaItem ? tag.duration : null,
    );
  }
}
