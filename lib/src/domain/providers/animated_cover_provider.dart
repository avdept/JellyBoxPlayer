import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/animated_cover_database_provider.dart';
import 'package:jplayer/src/data/storages/animated_cover_database.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

const animatedCoverRetryAfter = Duration(days: 30);

class HiddenAnimatedCoversNotifier extends StateNotifier<Set<String>> {
  HiddenAnimatedCoversNotifier(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now,
      super(const {}) {
    restored = reload();
  }

  final AnimatedCoverDatabase _store;
  final DateTime Function() _now;

  late final Future<void> restored;

  Future<void> reload() async {
    try {
      final ids = await _store.hiddenIds();
      if (mounted) state = ids;
    } on Object catch (error) {
      debugPrint('[AnimatedCover] could not load hidden covers: $error');
    }
  }

  bool isHidden(Uri url) =>
      state.contains(AnimatedCoverDatabase.hiddenIdOf(url));

  Future<void> hide(Uri url) async {
    final id = AnimatedCoverDatabase.hiddenIdOf(url);
    await _store.hide(id, _now());
    if (mounted) state = {...state, id};
  }

  Future<void> show(Uri url) async {
    final id = AnimatedCoverDatabase.hiddenIdOf(url);
    await _store.unhide(id);
    if (mounted) state = {...state}..remove(id);
  }

  Future<void> toggle(Uri url) => isHidden(url) ? show(url) : hide(url);

  Future<void> showAll() async {
    await _store.unhideAll();
    if (mounted) state = const {};
  }
}

final hiddenAnimatedCoversProvider =
    StateNotifierProvider<HiddenAnimatedCoversNotifier, Set<String>>(
      (ref) => HiddenAnimatedCoversNotifier(
        ref.watch(animatedCoverDatabaseProvider),
      ),
    );

final AutoDisposeProviderFamily<bool, Uri> animatedCoverHiddenProvider =
    Provider.autoDispose.family<bool, Uri>(
      (ref, url) => ref.watch(
        hiddenAnimatedCoversProvider.select(
          (ids) => ids.contains(AnimatedCoverDatabase.hiddenIdOf(url)),
        ),
      ),
    );

typedef AnimatedCoverQuery = ({String artist, String album});

final AutoDisposeFutureProviderFamily<Uri?, AnimatedCoverQuery>
animatedCoverSearchProvider = FutureProvider.autoDispose
    .family<Uri?, AnimatedCoverQuery>((ref, query) async {
      final store = ref.watch(animatedCoverDatabaseProvider);
      final key = AnimatedCoverDatabase.keyFor(
        artist: query.artist,
        album: query.album,
      );
      final cached = await store.get(key);
      if (cached != null) {
        final fresh =
            cached.url != null ||
            DateTime.now().difference(cached.checkedAt) <
                animatedCoverRetryAfter;
        if (fresh) return cached.url;
      }
      if (ref.read(isOfflineProvider)) return cached?.url;

      try {
        final found = await ref
            .read(animatedArtworkClientProvider)
            .search(artist: query.artist, album: query.album);
        await store.put(key, found?.url);
        return found?.url;
      } on Object catch (error) {
        debugPrint(
          '[AnimatedCover] lookup failed for "${query.album}": $error',
        );
        return cached?.url;
      }
    });

final AutoDisposeFutureProviderFamily<Uri?, LibraryItem> animatedCoverProvider =
    FutureProvider.autoDispose.family<Uri?, LibraryItem>((
      ref,
      album,
    ) async {
      if (!ref.watch(settingProvider(AppSetting.animatedCoversAlbum))) {
        return null;
      }
      final artist = album.albumArtist ?? album.albumArtists.firstOrNull?.name;
      if (artist == null || artist.isEmpty || album.name.isEmpty) return null;
      return ref.watch(
        animatedCoverSearchProvider((artist: artist, album: album.name)).future,
      );
    });

typedef PlayerAnimatedCoverQuery = ({
  AppSetting setting,
  String? artist,
  String? album,
});

final AutoDisposeFutureProviderFamily<Uri?, PlayerAnimatedCoverQuery>
playerAnimatedCoverProvider = FutureProvider.autoDispose
    .family<Uri?, PlayerAnimatedCoverQuery>((ref, query) async {
      if (!ref.watch(settingProvider(query.setting))) return null;
      final (:artist, :album, setting: _) = query;
      if (artist == null || artist.isEmpty || album == null || album.isEmpty) {
        return null;
      }
      return ref.watch(
        animatedCoverSearchProvider((artist: artist, album: album)).future,
      );
    });

final AutoDisposeFutureProvider<Uri?> nowPlayingAnimatedCoverProvider =
    FutureProvider.autoDispose<Uri?>((ref) async {
      if (!ref.watch(settingProvider(AppSetting.studioModeVideoCovers))) {
        return null;
      }
      final (artist, album) = ref.watch(
        settledMediaItemProvider.select((song) => (song?.artist, song?.album)),
      );
      if (artist == null || artist.isEmpty || album == null || album.isEmpty) {
        return null;
      }
      return ref.watch(
        animatedCoverSearchProvider((artist: artist, album: album)).future,
      );
    });
