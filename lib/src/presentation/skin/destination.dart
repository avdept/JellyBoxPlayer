import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/models/models.dart' hide LibraryPage;
import 'package:jplayer/src/domain/providers/favourites_provider.dart'
    show isLikedSongsId;
import 'package:jplayer/src/domain/providers/on_repeat_provider.dart'
    show isOnRepeatId;
import 'package:optional_features/catalog.dart';
import 'package:optional_features/genre_playlists.dart';

sealed class Destination {
  const Destination();

  factory Destination.forItem(LibraryItem item) {
    final id = item.id;
    if (isLikedSongsId(id)) return const FavouriteSongsDestination();
    if (isOnRepeatId(id)) return const OnRepeatDestination();
    if (isGeneratedPlaylistId(id)) return GeneratedPlaylistDestination(item);
    if (isInstantMixId(id)) return InstantMixDestination(item);
    return switch (item.kind) {
      ItemKind.artist => ArtistDestination(item),
      ItemKind.playlist => PlaylistDestination(item),
      ItemKind.genre => GenreDestination(item),
      ItemKind.album ||
      ItemKind.song ||
      ItemKind.library ||
      ItemKind.unknown => AlbumDestination(item),
    };
  }
}

final class HomeDestination extends Destination {
  const HomeDestination();
}

final class BrowseDestination extends Destination {
  const BrowseDestination();
}

final class NowPlayingDestination extends Destination {
  const NowPlayingDestination();
}

final class AlbumDestination extends Destination {
  const AlbumDestination(this.album);

  final LibraryItem album;
}

final class ArtistDestination extends Destination {
  const ArtistDestination(this.artist);

  final LibraryItem artist;
}

final class PlaylistDestination extends Destination {
  const PlaylistDestination(this.playlist);

  final LibraryItem playlist;
}

final class GenreDestination extends Destination {
  const GenreDestination(this.genre);

  final LibraryItem genre;
}

final class GeneratedPlaylistDestination extends Destination {
  const GeneratedPlaylistDestination(this.playlist);

  final LibraryItem playlist;
}

final class InstantMixDestination extends Destination {
  const InstantMixDestination(this.mix);

  final LibraryItem mix;
}

final class OnRepeatDestination extends Destination {
  const OnRepeatDestination();
}

final class FavouritesDestination extends Destination {
  const FavouritesDestination();
}

final class FavouriteSongsDestination extends Destination {
  const FavouriteSongsDestination();
}

final class CatalogArtistDestination extends Destination {
  const CatalogArtistDestination(this.artist);

  final CatalogArtist artist;
}

final class CatalogAlbumDestination extends Destination {
  const CatalogAlbumDestination(this.album);

  final CatalogAlbum album;
}

final class SearchResultsDestination extends Destination {
  const SearchResultsDestination(this.category);

  final ItemList category;
}

final class SettingsDestination extends Destination {
  const SettingsDestination({this.section});

  final String? section;
}

final class DownloadsDestination extends Destination {
  const DownloadsDestination();
}

final class SupportDestination extends Destination {
  const SupportDestination();
}

final class PaletteDestination extends Destination {
  const PaletteDestination();
}

final class QueueCacheDestination extends Destination {
  const QueueCacheDestination();
}

final class DevQueuesDestination extends Destination {
  const DevQueuesDestination();
}

final class ProfilesDestination extends Destination {
  const ProfilesDestination();
}

final class LibraryPickerDestination extends Destination {
  const LibraryPickerDestination();
}

final class LoginDestination extends Destination {
  const LoginDestination();
}

final class AddServerDestination extends Destination {
  const AddServerDestination({this.prefill});

  final Map<String, Object?>? prefill;
}
