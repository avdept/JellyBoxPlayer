import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

const searchCategories = [
  ItemList.albums,
  ItemList.artists,
  ItemList.playlists,
  ItemList.songs,
];

int searchSongsPreviewLimit({required bool isMobile}) => isMobile ? 8 : 20;

String get soundSearchLabel => S.current.soundsLike;

String searchCategoryLabel(ItemList category) => switch (category) {
  ItemList.albums => S.current.albums,
  ItemList.artists => S.current.artists,
  ItemList.genres => S.current.genres,
  ItemList.playlists => S.current.playlists,
  ItemList.songs => S.current.songs,
};

void openSearchResult(
  BuildContext context,
  WidgetRef ref,
  ItemList category,
  LibraryItem item,
) {
  switch (category) {
    case ItemList.albums:
      context.open(AlbumDestination(item));
    case ItemList.artists:
      context.open(ArtistDestination(item));
    case ItemList.playlists:
      ref.read(currentPlaylistProvider.notifier).setPlaylist(item);
      context.open(PlaylistDestination(item));
    case ItemList.genres:
      context.open(GenreDestination(item));
    case ItemList.songs:
      break;
  }
}
