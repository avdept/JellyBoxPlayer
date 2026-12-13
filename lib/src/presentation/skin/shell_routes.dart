import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/skin/destination.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

void openShellDestination(
  BuildContext context,
  Destination destination, {
  bool jump = false,
}) {
  void push(Routes route, [Object? extra]) => jump
      ? context.goNamed(route.name, extra: extra)
      : unawaited(
          context.pushNamed(branchAwareName(context, route), extra: extra),
        );
  switch (destination) {
    case HomeDestination():
      context.goNamed(Routes.home.name);
    case BrowseDestination():
      context.goNamed(Routes.browse.name);
    case NowPlayingDestination():
      unawaited(context.pushNamed(Routes.nowPlaying.name));
    case AlbumDestination(:final album):
      push(Routes.album, {'album': album});
    case ArtistDestination(:final artist):
      push(Routes.artist, {'artist': artist});
    case PlaylistDestination(:final playlist):
      push(Routes.playlist, {'playlist': playlist});
    case GenreDestination(:final genre):
      push(Routes.genre, {'genre': genre});
    case GeneratedPlaylistDestination(:final playlist):
      unawaited(
        context.pushNamed(
          Routes.homeGeneratedPlaylist.name,
          extra: {'playlist': playlist},
        ),
      );
    case InstantMixDestination(:final mix):
      final inBrowse = GoRouterState.of(
        context,
      ).matchedLocation.startsWith(Routes.browse.path);
      if (jump || inBrowse) {
        push(Routes.instantMix, {'mix': mix});
      } else {
        unawaited(
          context.pushNamed(Routes.homeInstantMix.name, extra: {'mix': mix}),
        );
      }
    case OnRepeatDestination():
      unawaited(context.pushNamed(Routes.homeOnRepeat.name));
    case FavouritesDestination():
      unawaited(context.pushNamed(Routes.homeFavourites.name));
    case FavouriteSongsDestination():
      unawaited(context.pushNamed(Routes.homeFavouriteSongs.name));
    case CatalogArtistDestination(:final artist):
      push(Routes.catalogArtist, {'artist': artist});
    case CatalogAlbumDestination(:final album):
      push(Routes.catalogAlbum, {'album': album});
    case SearchResultsDestination(:final category):
      unawaited(
        context.pushNamed(
          Routes.searchResults.name,
          extra: {'category': category},
        ),
      );
    case SettingsDestination(:final section):
      if (section == null) {
        context.goNamed(Routes.settings.name);
      } else {
        unawaited(
          context.pushNamed(
            Routes.settingsSection.name,
            pathParameters: {'section': section},
          ),
        );
      }
    case DownloadsDestination():
      context.goNamed(Routes.downloads.name);
    case SupportDestination():
      context.goNamed(Routes.support.name);
    case PaletteDestination():
      unawaited(context.pushNamed(Routes.palette.name));
    case QueueCacheDestination():
      unawaited(context.pushNamed(Routes.queueCache.name));
    case DevQueuesDestination():
      unawaited(context.pushNamed(Routes.devQueues.name));
    case ProfilesDestination() ||
        LibraryPickerDestination() ||
        LoginDestination() ||
        AddServerDestination():
      break;
  }
}
