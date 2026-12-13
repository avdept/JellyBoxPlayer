import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/media_server_client_provider.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/set_playback_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';
import 'package:just_audio/just_audio.dart' show LoopMode;

class PlaybackToggles {
  const PlaybackToggles(this._ref);

  final ProviderContainer _ref;

  Future<void> toggleShuffle() {
    final enabled = _ref.read(playbackProvider).shuffleEnabled;
    return _ref.read(playbackProvider.notifier).setShuffle(enabled: !enabled);
  }

  Future<void> toggleRepeat() {
    final player = _ref.read(playerProvider);
    return player.setLoopMode(switch (player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    });
  }

  Future<void> toggleFavourite() async {
    final song = _currentSong;
    if (song == null) return;
    await setFavourite(favourite: !song.userData.isFavorite);
  }

  LibraryItem? get _currentSong {
    final state = _ref.read(playbackProvider);
    final index = state.currentMediaIndex;
    return index == null ? null : state.songs.elementAtOrNull(index);
  }

  Future<bool> setFavourite({required bool favourite}) async {
    final song = _currentSong;
    if (song == null || _ref.read(isOfflineProvider)) return false;
    try {
      await _ref
          .read(mediaServerClientProvider)
          .setFavorite(song.id, favorite: favourite);
    } on Object {
      return false;
    }
    _ref.invalidate(favouriteSongsProvider);
    _ref.read(favouritesChangedProvider.notifier).state++;
    _ref
        .read(playbackProvider.notifier)
        .updateSong(
          song.copyWith(
            userData: song.userData.copyWith(isFavorite: favourite),
          ),
        );
    return true;
  }

  Future<void> startInstantMix() async {
    final state = _ref.read(playbackProvider);
    final index = state.currentMediaIndex;
    final song = index == null ? null : state.songs.elementAtOrNull(index);
    if (song == null || song.isRadioStream || _ref.read(isOfflineProvider)) {
      debugPrint(
        '[InstantMix] skipped: song=${song?.id} '
        'radio=${song?.isRadioStream} offline=${_ref.read(isOfflineProvider)}',
      );
      return;
    }
    final mixes = _ref.read(instantMixesProvider.notifier);
    final playing = state.album?.id;
    if (playing != null && mixes.byId(playing)?.seed.id == song.id) {
      debugPrint('[InstantMix] mix for ${song.id} already playing');
      return;
    }
    final InstantMix? mix;
    try {
      mix = await mixes.create(song);
    } on Object catch (error) {
      debugPrint('[InstantMix] create failed for ${song.id}: $error');
      return;
    }
    if (mix == null) {
      debugPrint('[InstantMix] server returned no mix for ${song.id}');
      return;
    }
    final result = await _ref
        .read(setPlaybackProvider.notifier)
        .playInstantMix(mix);
    debugPrint(
      '[InstantMix] ${song.id}: ${mix.songs.length} songs, result=$result',
    );
    if (result != SetPlaybackResult.started) return;
    final after = _ref.read(playbackProvider);
    final at = after.currentMediaIndex;
    if (at == null ||
        after.songs.elementAtOrNull(at)?.id != song.id ||
        at + 1 >= after.songs.length) {
      return;
    }
    await _ref.read(playbackProvider.notifier).next();
  }
}
