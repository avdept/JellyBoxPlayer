import 'package:collection/collection.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/favourites_provider.dart';
import 'package:jplayer/src/domain/providers/home_sections_provider.dart';
import 'package:jplayer/src/domain/providers/instant_mix_provider.dart';
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/todays_playlists_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

class HomeActions {
  const HomeActions(this._ref);

  final Ref _ref;

  void refreshSections() {
    _ref
      ..invalidate(recentlyAddedAlbumsProvider)
      ..invalidate(homePlaylistsProvider)
      ..invalidate(frequentlyPlayedAlbumsProvider);
    if (!_ref.read(settingProvider(AppSetting.recentReleasesHidden))) {
      _ref.invalidate(recentReleasesProvider);
    }
    if (!_ref.read(settingProvider(AppSetting.recentlyPlayedHidden))) {
      _ref.invalidate(recentlyPlayedAlbumsProvider);
    }
    if (!_ref.read(settingProvider(AppSetting.favouritesHidden))) {
      _ref
        ..invalidate(favouriteAlbumsProvider)
        ..invalidate(favouritePlaylistsProvider);
    }
    if (!_ref.read(settingProvider(AppSetting.generatedPlaylistsDisabled))) {
      _ref.read(currentDayProvider.notifier).check();
    }
  }

  void refreshSectionsIfOnline() {
    if (_ref.read(isOfflineProvider)) return;
    refreshSections();
  }

  void refreshFavourites() => _ref
    ..invalidate(favouriteAlbumsProvider)
    ..invalidate(favouritePlaylistsProvider);

  Future<void> reloadFavourites() async {
    refreshFavourites();
    await Future.wait([
      _ref.read(favouritePlaylistsProvider.future),
      _ref.read(favouriteAlbumsProvider.future),
    ]);
  }
}

final homeActionsProvider = Provider<HomeActions>(HomeActions.new);

final AutoDisposeProvider<AsyncValue<List<LibraryItem>>>
homePlaylistCardsProvider = Provider.autoDispose((ref) {
  final server = ref.watch(homePlaylistsProvider);
  final kept = server.isLoading && server.hasValue
      ? AsyncValue.data(server.requireValue)
      : server;
  return kept.whenData(
    (list) => [
      ?ref.watch(likedSongsPlaylistProvider),
      ?ref.watch(onRepeatCardProvider).valueOrNull,
      ...ref.watch(smartPlaylistItemsProvider),
      ...list,
    ],
  );
});

final AutoDisposeProviderFamily<List<LibraryItem>?, String>
mixCoverSongsProvider = Provider.autoDispose.family((ref, id) {
  if (ref.watch(customPlaylistCoverProvider(id)) != null) return null;
  final List<LibraryItem>? songs;
  if (isInstantMixId(id)) {
    songs = ref
        .watch(libraryInstantMixesProvider)
        .firstWhereOrNull((mix) => mix.item.id == id)
        ?.songs
        .take(4)
        .toList();
  } else {
    songs = ref
        .watch(todaysPlaylistsProvider)
        .valueOrNull
        ?.firstWhereOrNull((candidate) => candidate.item.id == id)
        ?.coverSongs;
  }
  return songs == null || songs.isEmpty ? null : songs;
});

List<LibraryItem> distinctCovers(List<LibraryItem> songs) {
  final seen = <String>{};
  return [
    for (final song in songs)
      if (seen.add(song.albumId ?? song.id)) song,
  ];
}

final AutoDisposeFutureProviderFamily<List<LibraryItem>, String>
mixCoverPoolProvider = FutureProvider.autoDispose.family((ref, id) async {
  final shown = ref.watch(mixCoverSongsProvider(id));
  if (shown == null) return const [];
  if (isInstantMixId(id)) {
    final songs = ref
        .watch(libraryInstantMixesProvider)
        .firstWhereOrNull((mix) => mix.item.id == id)
        ?.songs;
    return distinctCovers([...shown, ...?songs]);
  }
  try {
    final songs = await loadGeneratedPlaylistSongs(
      ref,
      playlistId: id,
      isOffline: ref.read(isOfflineProvider),
    );
    return distinctCovers([...shown, ...songs]);
  } on Object {
    return distinctCovers(shown);
  }
});
