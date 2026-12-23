import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/presentation/screen_factory.dart';
import 'package:jplayer/src/presentation/shell/companion_import.dart';
import 'package:jplayer/src/presentation/skin/shell_routes.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/widgets/companion_import_panel.dart';
import 'package:jplayer/src/presentation/widgets/landscape_player.dart';
import 'package:jplayer/src/presentation/widgets/volume_hud.dart';

class ClassicSkin extends Skin {
  const ClassicSkin();

  static const _screens = ScreenFactory();

  @override
  String get id => defaultSkinId;

  @override
  String get label => 'Classic';

  @override
  ThemeData theme(WidgetRef ref) => _screens.theme(ref);

  @override
  Widget wrapApp(Widget child) =>
      supportsLandscapePlayer ? LandscapePlayerScope(child: child) : child;

  @override
  Widget get volumeHud => const VolumeHud();

  @override
  CompanionUi get companionUi => classicCompanionUi;

  @override
  SkinNavigator get navigator => const ClassicNavigator();

  static String startLocation(WidgetRef ref) =>
      switch (ref.read(defaultStartPageProvider)) {
        StartPage.home => Routes.home.path,
        StartPage.browse => Routes.browse.path,
      };

  @override
  GoRouter createRouter(SkinHost host) => GoRouter(
    initialLocation: '/',
    navigatorKey: host.navigatorKey,
    refreshListenable: host.refresh,
    redirect: (context, state) =>
        host.redirect(context, state, start: () => startLocation(host.ref)),
    routes: [
      ...host.setupRoutes,
      GoRoute(
        path: Routes.nowPlaying.path,
        name: Routes.nowPlaying.name,
        parentNavigatorKey: host.navigatorKey,
        pageBuilder: (context, state) =>
            _screens.nowPlayingPage(context, state),
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, shell) =>
            _screens.mainPage(context, state, shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home.path,
                name: Routes.home.name,
                pageBuilder: (context, state) =>
                    _screens.homePage(context, state),
                routes: [
                  GoRoute(
                    path: Routes.homeAlbum.path,
                    name: Routes.homeAlbum.name,
                    pageBuilder: (context, state) =>
                        _screens.albumPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeArtist.path,
                    name: Routes.homeArtist.name,
                    pageBuilder: (context, state) =>
                        _screens.artistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeCatalogArtist.path,
                    name: Routes.homeCatalogArtist.name,
                    pageBuilder: (context, state) =>
                        _screens.catalogArtistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeCatalogAlbum.path,
                    name: Routes.homeCatalogAlbum.name,
                    pageBuilder: (context, state) =>
                        _screens.catalogAlbumPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homePlaylist.path,
                    name: Routes.homePlaylist.name,
                    pageBuilder: (context, state) =>
                        _screens.playlistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeGenre.path,
                    name: Routes.homeGenre.name,
                    pageBuilder: (context, state) =>
                        _screens.genrePage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeGeneratedPlaylist.path,
                    name: Routes.homeGeneratedPlaylist.name,
                    pageBuilder: (context, state) =>
                        _screens.generatedPlaylistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeInstantMix.path,
                    name: Routes.homeInstantMix.name,
                    pageBuilder: (context, state) =>
                        _screens.instantMixPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeOnRepeat.path,
                    name: Routes.homeOnRepeat.name,
                    pageBuilder: (context, state) =>
                        _screens.onRepeatPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.homeFavourites.path,
                    name: Routes.homeFavourites.name,
                    pageBuilder: (context, state) =>
                        _screens.favouritesPage(context, state),
                    routes: [
                      GoRoute(
                        path: Routes.homeFavouriteSongs.path,
                        name: Routes.homeFavouriteSongs.name,
                        pageBuilder: (context, state) =>
                            _screens.favouriteSongsPage(context, state),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.browse.path,
                name: Routes.browse.name,
                pageBuilder: (context, state) =>
                    _screens.browsePage(context, state),
                routes: [
                  GoRoute(
                    path: Routes.album.path,
                    name: Routes.album.name,
                    pageBuilder: (context, state) =>
                        _screens.albumPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.artist.path,
                    name: Routes.artist.name,
                    pageBuilder: (context, state) =>
                        _screens.artistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.catalogArtist.path,
                    name: Routes.catalogArtist.name,
                    pageBuilder: (context, state) =>
                        _screens.catalogArtistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.catalogAlbum.path,
                    name: Routes.catalogAlbum.name,
                    pageBuilder: (context, state) =>
                        _screens.catalogAlbumPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.playlist.path,
                    name: Routes.playlist.name,
                    pageBuilder: (context, state) =>
                        _screens.playlistPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.genre.path,
                    name: Routes.genre.name,
                    pageBuilder: (context, state) =>
                        _screens.genrePage(context, state),
                  ),
                  GoRoute(
                    path: Routes.instantMix.path,
                    name: Routes.instantMix.name,
                    pageBuilder: (context, state) =>
                        _screens.instantMixPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.searchResults.path,
                    name: Routes.searchResults.name,
                    pageBuilder: (context, state) =>
                        _screens.searchResultsPage(context, state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings.path,
                name: Routes.settings.name,
                pageBuilder: (context, state) =>
                    _screens.settingsPage(context, state),
                routes: [
                  GoRoute(
                    path: Routes.settingsSection.path,
                    name: Routes.settingsSection.name,
                    pageBuilder: (context, state) =>
                        _screens.settingsSectionPage(context, state),
                  ),
                  GoRoute(
                    path: Routes.palette.path,
                    name: Routes.palette.name,
                    pageBuilder: (context, state) =>
                        _screens.palettePage(context, state),
                  ),
                  GoRoute(
                    path: Routes.queueCache.path,
                    name: Routes.queueCache.name,
                    pageBuilder: (context, state) =>
                        _screens.queueCachePage(context, state),
                  ),
                  GoRoute(
                    path: Routes.devQueues.path,
                    name: Routes.devQueues.name,
                    pageBuilder: (context, state) =>
                        _screens.devQueuesPage(context, state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.downloads.path,
                name: Routes.downloads.name,
                pageBuilder: (context, state) =>
                    _screens.downloadsPage(context, state),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.support.path,
                name: Routes.support.name,
                pageBuilder: (context, state) =>
                    _screens.supportPage(context, state),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class ClassicNavigator extends SkinNavigator {
  const ClassicNavigator();

  @override
  bool hasPage(Destination destination) => true;

  @override
  void openPage(
    BuildContext context,
    Destination destination, {
    required bool jump,
  }) => openShellDestination(context, destination, jump: jump);
}
