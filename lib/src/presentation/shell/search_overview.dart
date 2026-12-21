import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

enum SearchOverviewState { offline, searching, failed, nothing, results }

String get searchOfflineMessage => S.current.offlineSearchNotice;

typedef SoundMixCard = ({
  LibraryItem item,
  List<LibraryItem> songs,
  void Function(BuildContext context) open,
  Future<void> Function() play,
});

typedef SearchOverview = ({
  SearchOverviewState state,
  SoundMixCard? soundMix,
  Map<ItemList, List<LibraryItem>> sections,
  AsyncValue<List<SimilarArtist>>? catalogArtists,
});

SearchOverview searchOverview(WidgetRef ref, {bool isPending = false}) {
  if (ref.watch(isOfflineProvider)) {
    return (
      state: SearchOverviewState.offline,
      soundMix: null,
      sections: const {},
      catalogArtists: null,
    );
  }

  final sections = {
    for (final category in searchCategories)
      category: ref.watch(searchItemsProvider(category)),
  };
  final soundMatches = ref.watch(soundSearchProvider);
  final soundItems = soundMatches.valueOrNull ?? const <LibraryItem>[];
  final localArtists =
      sections[ItemList.artists]?.valueOrNull?.items ?? const <LibraryItem>[];
  final catalogArtists = ref
      .watch(catalogArtistSearchProvider)
      .whenData((found) => catalogArtistsOutsideLibrary(found, localArtists));
  final hasItems =
      soundItems.isNotEmpty ||
      (catalogArtists.valueOrNull?.isNotEmpty ?? false) ||
      sections.values.any(
        (section) => section.valueOrNull?.items.isNotEmpty ?? false,
      );

  if (!hasItems) {
    final isSearching =
        isPending ||
        soundMatches.isLoading ||
        catalogArtists.isLoading ||
        sections.values.any((section) => section.isLoading);
    final hasError = sections.values.any((section) => section.hasError);
    return (
      state: isSearching
          ? SearchOverviewState.searching
          : hasError
          ? SearchOverviewState.failed
          : SearchOverviewState.nothing,
      soundMix: null,
      sections: const {},
      catalogArtists: null,
    );
  }

  return (
    state: SearchOverviewState.results,
    soundMix: soundItems.isEmpty ? null : _soundMix(ref, soundItems),
    sections: {
      for (final entry in sections.entries)
        entry.key: entry.value.valueOrNull?.items ?? const [],
    },
    catalogArtists: ref.watch(catalogSourcesProvider).isEmpty
        ? null
        : catalogArtists,
  );
}

SoundMixCard _soundMix(WidgetRef ref, List<LibraryItem> songs) {
  final query = ref.watch(searchProvider)?.trim() ?? '';
  final seed = soundMixSeed(query);

  InstantMix? register() => ref.read(soundSearchProvider.notifier).mix();

  return (
    item: seed.copyWith(name: S.current.nameMix(seed.name)),
    songs: songs,
    open: (context) {
      final mix = register();
      if (mix == null) return;
      context.open(InstantMixDestination(mix.item));
    },
    play: () async {
      final mix = register();
      if (mix == null) return;
      await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
    },
  );
}

Future<void> playSongFromList(
  WidgetRef ref,
  LibraryItem song,
  List<LibraryItem> songs,
) => ref
    .read(playbackProvider.notifier)
    .play(
      song,
      songs,
      LibraryItem(
        id: song.albumId ?? song.id,
        name: song.albumName ?? '',
        kind: ItemKind.album,
        albumArtist: song.albumArtist,
        albumArtists: song.albumArtists,
        images: song.images,
      ),
    );
