import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/skin/shell_routes.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/tv/tv_screen_factory.dart';
import 'package:jplayer/src/presentation/widgets/volume_hud.dart';

class TvSkin extends Skin {
  const TvSkin();

  static const _pages = TvScreenFactory();

  @override
  String get id => 'tv';

  @override
  String get label => 'TV';

  @override
  ThemeData theme(WidgetRef ref) => _pages.theme(ref);

  @override
  Widget get volumeHud => const VolumeHud();

  @override
  SkinNavigator get navigator => const TvNavigator();

  @override
  GoRouter createRouter(SkinHost host) => GoRouter(
    initialLocation: '/',
    navigatorKey: host.navigatorKey,
    refreshListenable: host.refresh,
    redirect: (context, state) =>
        host.redirect(context, state, start: () => Routes.home.path),
    routes: [
      ...host.setupRoutes,
      GoRoute(
        path: Routes.nowPlaying.path,
        name: Routes.nowPlaying.name,
        parentNavigatorKey: host.navigatorKey,
        pageBuilder: _pages.nowPlayingPage,
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: _pages.mainPage,
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home.path,
                name: Routes.home.name,
                pageBuilder: _pages.homePage,
                routes: [
                  _route(Routes.homeAlbum, _pages.albumPage),
                  _route(Routes.homeArtist, _pages.artistPage),
                  _route(Routes.homePlaylist, _pages.playlistPage),
                  _route(Routes.homeGenre, _pages.genrePage),
                  _route(
                    Routes.homeGeneratedPlaylist,
                    _pages.generatedPlaylistPage,
                  ),
                  _route(Routes.homeOnRepeat, _pages.onRepeatPage),
                  _route(Routes.homeFavouriteSongs, _pages.favouriteSongsPage),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.browse.path,
                name: Routes.browse.name,
                pageBuilder: _pages.browsePage,
                routes: [
                  _route(Routes.album, _pages.albumPage),
                  _route(Routes.artist, _pages.artistPage),
                  _route(Routes.playlist, _pages.playlistPage),
                  _route(Routes.genre, _pages.genrePage),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings.path,
                name: Routes.settings.name,
                pageBuilder: _pages.settingsPage,
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static GoRoute _route(Routes route, GoRouterPageBuilder builder) =>
      GoRoute(path: route.path, name: route.name, pageBuilder: builder);
}

class TvNavigator extends SkinNavigator {
  const TvNavigator();

  @override
  bool hasPage(Destination destination) => switch (destination) {
    HomeDestination() ||
    BrowseDestination() ||
    NowPlayingDestination() ||
    AlbumDestination() ||
    ArtistDestination() ||
    PlaylistDestination() ||
    GenreDestination() ||
    GeneratedPlaylistDestination() ||
    OnRepeatDestination() ||
    FavouriteSongsDestination() => true,
    SettingsDestination(:final section) => section == null,
    _ => false,
  };

  @override
  void openPage(
    BuildContext context,
    Destination destination, {
    required bool jump,
  }) => openShellDestination(context, destination, jump: jump);
}
