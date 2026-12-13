import 'dart:async';
import 'dart:io' show Platform;

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/car/car_content.dart';
import 'package:jplayer/src/core/car/voice_requests.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

class SiriHandler {
  SiriHandler(this._ref, this._content)
    : _voice = VoiceRequests(_ref, _content);

  static const channel = MethodChannel('com.prodigytech.jellybox/siri');
  static const vocabularyDelay = Duration(seconds: 5);

  final ProviderContainer _ref;
  final CarContent _content;
  final VoiceRequests _voice;
  Timer? _vocabularyTimer;
  List<String>? _sentVocabulary;

  static void initialize(ProviderContainer ref, CarContent content) {
    if (!Platform.isIOS) return;
    final handler = SiriHandler(ref, content);
    channel.setMethodCallHandler(handler.handle);
    channel.invokeMethod<void>('ready').ignore();
    handler._watchVocabulary();
  }

  Future<Map<String, Object?>> handle(MethodCall call) async {
    final args = switch (call.arguments) {
      final Map<Object?, Object?> map => map.cast<String, Object?>(),
      _ => const <String, Object?>{},
    };
    await _restored();
    debugPrint('[Siri] ${call.method} $args');
    final reply = switch (call.method) {
      'resolve' => await _resolve(args),
      'play' => _status(await _play(args)),
      'like' => _status(await _voice.setLiked(liked: args['liked'] != false)),
      'resolvePlaylist' => await _resolvePlaylist(args),
      'addToPlaylist' => _status(
        await _voice.addCurrentSong(_string(args, 'name')),
      ),
      _ => throw MissingPluginException(call.method),
    };
    debugPrint('[Siri] ${call.method} -> $reply');
    return reply;
  }

  Future<void> _restored() async {
    try {
      await _ref.read(authProvider.future);
    } on Object {
      return;
    }
  }

  Future<Map<String, Object?>> _resolve(Map<String, Object?> args) async {
    final query = _query(args);
    if (query.isEmpty) return {..._status(VoiceResult.done), 'type': 'resume'};
    if (!_content.isSignedIn) return _status(VoiceResult.signedOut);
    final match = await _voice.find(query);
    if (match == null) return _status(VoiceResult.notFound);
    return {
      ..._status(VoiceResult.done),
      'type': match.type,
      'id': match.entry.id,
      'title': match.entry.title,
      'subtitle': match.entry.subtitle,
      'context': ?match.songContext,
    };
  }

  Future<VoiceResult> _play(Map<String, Object?> args) {
    final shuffle = args['shuffle'] == true;
    final type = _string(args, 'type');
    final id = _string(args, 'id');
    if (type.isNotEmpty && id.isNotEmpty) {
      return _voice.playItem(
        type,
        id,
        songContext: args['context'] as String?,
        shuffle: shuffle,
      );
    }
    return _voice.play(
      type == 'resume' ? const VoiceQuery() : _query(args),
      shuffle: shuffle,
    );
  }

  Future<Map<String, Object?>> _resolvePlaylist(
    Map<String, Object?> args,
  ) async {
    if (!_content.isSignedIn) return _status(VoiceResult.signedOut);
    final playlist = await _voice.findPlaylist(_string(args, 'name'));
    if (playlist == null) return _status(VoiceResult.notFound);
    return {
      ..._status(VoiceResult.done),
      'id': playlist.id,
      'name': playlist.name,
    };
  }

  void _watchVocabulary() {
    _ref.listen(
      currentUserProvider.select((user) => user?.userId),
      fireImmediately: true,
      (previous, next) => _scheduleVocabulary(),
    );
    _content.contentChanged.listen((_) => _scheduleVocabulary());
  }

  void _scheduleVocabulary() {
    _vocabularyTimer?.cancel();
    _vocabularyTimer = Timer(
      vocabularyDelay,
      () => unawaited(_sendVocabulary()),
    );
  }

  Future<void> _sendVocabulary() async {
    final List<String> names;
    try {
      names = await _voice.playlistNames();
    } on Object {
      return;
    }
    if (const ListEquality<String>().equals(names, _sentVocabulary)) return;
    _sentVocabulary = names;
    await channel
        .invokeMethod<void>('vocabulary', {'playlists': names})
        .catchError((Object _) {});
  }

  static VoiceQuery _query(Map<String, Object?> args) => VoiceQuery(
    name: _string(args, 'name'),
    artist: _string(args, 'artist'),
    album: _string(args, 'album'),
    focus: VoiceFocus.values.asNameMap()[args['focus']] ?? VoiceFocus.any,
  );

  static String _string(Map<String, Object?> args, String key) =>
      args[key] as String? ?? '';

  static Map<String, Object?> _status(VoiceResult result) => {
    'status': result.name,
  };
}
