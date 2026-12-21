import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

mixin BrowseData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  void notify(String message);

  void scrollToIndex(int index);

  void onSearchReset() {}

  Future<bool?> confirmDeletePlaylist(LibraryItem playlist);

  late final ValueNotifier<ItemList> currentView;
  final ValueNotifier<String> searchQuery = ValueNotifier<String>('');
  Timer? _searchDebounce;
  Timer? _letterDebounce;
  int _jumpSequence = 0;

  @override
  void initState() {
    super.initState();
    final initialView = _shownView(ref.read(browseViewRequestProvider));
    currentView = ValueNotifier(initialView)
      ..addListener(() => _restoreSort(currentView.value));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(browseViewRequestProvider.notifier).state = null;
      if (ref.read(filterProvider) == _savedSort(initialView)) return;
      _restoreSort(initialView);
    });
  }

  @override
  void dispose() {
    currentView.dispose();
    searchQuery.dispose();
    _searchDebounce?.cancel();
    _letterDebounce?.cancel();
    super.dispose();
  }

  void listenBrowseState() {
    ref
      ..listen(
        defaultBrowseTabProvider,
        (previous, next) => currentView.value = next,
      )
      ..listen(visibleBrowseTabsProvider, (previous, next) {
        if (!next.contains(currentView.value)) {
          currentView.value = ref.read(defaultBrowseTabProvider);
        }
      })
      ..listen(browseViewRequestProvider, (previous, next) {
        if (next == null) return;
        currentView.value = _shownView(next);
        ref.read(browseViewRequestProvider.notifier).state = null;
      })
      ..listen(browseTabSelectedProvider, (previous, next) => onSearchReset())
      ..listen(libraryScopeProvider, (previous, next) => onSearchReset());
  }

  ItemList _shownView(ItemList? requested) =>
      requested != null &&
          ref.read(visibleBrowseTabsProvider).contains(requested)
      ? requested
      : ref.read(defaultBrowseTabProvider);

  Filter _savedSort(ItemList view) {
    final saved = ref.read(browseSortProvider(view));
    final capabilities = ref.read(serverCapabilitiesProvider);
    final offered = view.sortOptions(
      albumRatingSort: capabilities.albumRatingSort,
      albumPlayedSort: capabilities.albumPlayedSort,
      artistRatingSort: capabilities.artistRatingSort,
    );
    if (offered.contains(saved.orderBy)) return saved;
    return Filter(
      orderBy: view.defaultSortField,
      desc: view.defaultSortDescending,
    );
  }

  void _restoreSort(ItemList view) {
    final sort = _savedSort(view);
    ref
        .read(filterProvider.notifier)
        .filter(field: sort.orderBy, desc: sort.desc);
  }

  void applySort(EntityFilter? value) {
    if (value == null) return;
    final next = ref.read(filterProvider).select(value);
    ref
        .read(filterProvider.notifier)
        .filter(field: next.orderBy, desc: next.desc);
    final serverId = ref.read(currentServerIdProvider);
    if (serverId == null) return;
    ref
        .read(appSettingsProvider.notifier)
        .setBrowseSort(serverId, currentView.value, next);
  }

  void onSearchChanged(String query) {
    searchQuery.value = query.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 500), () {
      ref.read(searchProvider.notifier).state = query.trim();
    });
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    searchQuery.value = '';
    ref.read(searchProvider.notifier).state = null;
  }

  void onLetterSelected(String letter) {
    _letterDebounce?.cancel();
    _letterDebounce = Timer(
      const Duration(milliseconds: 80),
      () => unawaited(_jumpToLetter(letter)),
    );
  }

  Future<void> _jumpToLetter(String letter) async {
    final view = currentView.value;
    final sequence = ++_jumpSequence;
    final index = await ref
        .read(itemListProvider(view).notifier)
        .indexOfLetter(letter);
    if (index == null ||
        !mounted ||
        sequence != _jumpSequence ||
        currentView.value != view) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && sequence == _jumpSequence) scrollToIndex(index);
    });
  }

  LibraryItem? itemAt(ItemList view, PagedItems list, int index) {
    ref.read(itemListProvider(view).notifier).touchPage(index ~/ list.pageSize);
    return list.itemAt(index);
  }

  Future<void> loadMore() => searchQuery.value.isNotEmpty
      ? Future<void>.value()
      : ref.read(itemListProvider(currentView.value).notifier).loadMore();

  Future<void> onPlaySetPressed(LibraryItem item, ItemList view) async {
    final notifier = ref.read(setPlaybackProvider.notifier);
    try {
      final result = await switch (view) {
        ItemList.albums => notifier.playAlbum(item),
        ItemList.artists => notifier.playArtist(item),
        ItemList.genres => notifier.playGenre(item),
        ItemList.playlists => notifier.playPlaylist(item),
        ItemList.songs => Future.value(SetPlaybackResult.busy),
      };
      if (result == SetPlaybackResult.empty) {
        notify(S.current.nothingToPlayIn(item.name));
      }
    } on Object catch (_) {
      notify(S.current.couldNotStartPlaying(item.name));
    }
  }

  Future<void> onShuffleAll() async {
    SetPlaybackResult? result;
    try {
      result = await ref.read(setPlaybackProvider.notifier).shuffleAll();
    } on Object {
      result = null;
    }
    final message = switch (result) {
      SetPlaybackResult.started || SetPlaybackResult.busy => null,
      SetPlaybackResult.empty => S.current.noSongsToShuffle,
      null => S.current.couldNotShuffleYourSongs,
    };
    if (message != null) notify(message);
  }

  void onSongTap(LibraryItem song, List<LibraryItem> allSongs) {
    final syntheticAlbum = LibraryItem(
      id: song.albumId ?? song.id,
      name: song.albumName ?? '',
      kind: ItemKind.album,
      albumArtist: song.albumArtist,
      albumArtists: song.albumArtists,
      images: song.images,
    );
    ref.read(playbackProvider.notifier).play(song, allSongs, syntheticAlbum);
  }

  Future<void> onSongLikePressed(LibraryItem song) =>
      onItemLikePressed(song, ItemList.songs);

  Future<void> onSongRated(LibraryItem song, int rating) async {
    final updated = await rateItem(ref, song, rating);
    ref.read(itemListProvider(ItemList.songs).notifier).updateItem(updated);
  }

  Future<void> onItemLikePressed(LibraryItem item, ItemList view) async {
    final isFavorite = item.userData.isFavorite;
    await ref
        .read(libraryActionsProvider)
        .setFavourite(item, favourite: !isFavorite);
    ref
        .read(itemListProvider(view).notifier)
        .updateItem(
          item.copyWith(
            userData: item.userData.copyWith(isFavorite: !isFavorite),
          ),
        );
  }

  Future<void> onDeletePlaylist(LibraryItem playlist) async {
    final shouldDelete = await confirmDeletePlaylist(playlist);
    if ((shouldDelete ?? false) && mounted) {
      await ref.read(libraryActionsProvider).deletePlaylist(playlist.id);
    }
  }
}
