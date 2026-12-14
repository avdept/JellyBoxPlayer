import 'dart:async' show Timer, scheduleMicrotask, unawaited;
import 'dart:io' show Platform;
import 'dart:ui' show AppExitResponse;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/core/enums/enums.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/core/window/close_behavior.dart';
import 'package:jplayer/src/core/window/shutdown_hooks.dart';
import 'package:jplayer/src/core/window/window_close_sequence.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/window_placement_storage.dart';
import 'package:jplayer/src/domain/providers/cast_failure_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';
import 'package:jplayer/src/domain/providers/current_library_provider.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/domain/providers/download_sync_provider.dart';
import 'package:jplayer/src/domain/providers/forward_cache_provider.dart';
import 'package:jplayer/src/domain/providers/infinite_play_provider.dart';
import 'package:jplayer/src/domain/providers/playback_provider.dart';
import 'package:jplayer/src/domain/providers/player_bar_provider.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/domain/providers/studio_mode_provider.dart';
import 'package:jplayer/src/domain/providers/system_volume_provider.dart';
import 'package:jplayer/src/presentation/themes/themes.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_design_scale.dart';
import 'package:jplayer/src/presentation/widgets/back_input.dart';
import 'package:jplayer/src/presentation/widgets/companion_drop_target.dart';
import 'package:jplayer/src/presentation/widgets/keep_screen_awake.dart';
import 'package:jplayer/src/presentation/widgets/landscape_player.dart';
import 'package:jplayer/src/presentation/widgets/playback_keyboard_shortcuts.dart';
import 'package:jplayer/src/presentation/widgets/volume_hud.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/player_provider.dart';
import 'package:jplayer/src/providers/profile_gate_provider.dart';
import 'package:jplayer/src/screen_factory.dart';
import 'package:window_manager/window_manager.dart';

class MediaKeyHandler {
  static const MethodChannel _channel = MethodChannel('mediakeys_proxy');

  static void initialize(WidgetRef ref) {
    _channel.setMethodCallHandler((MethodCall call) async {
      if (call.method == 'mediaKeyPressed') {
        _handleMediaKey(call.arguments as String, ref);
      }
    });
  }

  static void _handleMediaKey(String event, WidgetRef ref) => switch (event) {
    'playPause' => ref.read(barControlsProvider).togglePlay(),
    'next' => ref.read(barControlsProvider).next(),
    'prev' => ref.read(barControlsProvider).previous(),
    _ => debugPrint('Unknown event: $event'),
  };
}

class App extends ConsumerStatefulWidget {
  const App({
    required this.screenFactory,
    this.initialRoute,
    super.key,
  });

  final ScreenFactory screenFactory;
  final String? initialRoute;

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App>
    with WidgetsBindingObserver, WindowListener {
  late final GoRouter _router;
  final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final _scaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();
  final _authState = ValueNotifier<bool?>(null);
  final _profilePending = ValueNotifier<bool>(false);
  LibraryItem? _selectedLibrary;
  Timer? _resizeTimer;
  Timer? _moveTimer;
  AppLifecycleListener? _lifecycleListener;
  var _playbackRestoreStarted = false;
  late final WindowCloseSequence _closeSequence;
  CloseBehavior? _closeBehavior;

  @override
  void initState() {
    super.initState();
    MediaKeyHandler.initialize(ref);
    final auth = ref.read(authProvider);
    _authState.value = auth.hasError ? false : auth.valueOrNull;
    _profilePending.value = ref.read(profilePickerPendingProvider);
    _selectedLibrary = ref.read(currentLibraryProvider).valueOrNull;
    if (_selectedLibrary != null) {
      _maybeRestorePlayback();
    }
    initRoutes();
    WidgetsBinding.instance.addObserver(this);
    if (_tracksWindowPlacement) windowManager.addListener(this);
    if (CloseBehavior.supported) {
      _closeSequence = WindowCloseSequence(
        steps: [
          CloseStep(() => ref.read(playbackProvider.notifier).reportExit()),
          CloseStep(_disposePlayers, timeout: const Duration(seconds: 10)),
        ],
        destroy: windowManager.destroy,
      );
      _closeBehavior = CloseBehavior(quit: _quit)
        ..start(ref.read(closeActionProvider));
      ref.listenManual(
        closeActionProvider,
        (_, action) => unawaited(_closeBehavior?.apply(action)),
      );
    }
    _watchDayRollover();
  }

  bool get _tracksWindowPlacement =>
      Platform.isMacOS || Platform.isWindows || Platform.isLinux;

  Future<void> _quit() =>
      Platform.isMacOS ? windowManager.destroy() : _closeSequence();

  Future<void> _disposePlayers() async {
    await Future.wait([
      ref.read(playerProvider).dispose(),
      ShutdownHooks.instance.run(),
    ]);
  }

  @override
  void onWindowMoved() {
    if (!_tracksWindowPlacement) return;
    _moveTimer?.cancel();
    _moveTimer = Timer(
      const Duration(seconds: 2),
      () async {
        _moveTimer = null;
        if (supportsWindowFullscreen && await windowManager.isFullScreen()) {
          return;
        }
        if (await windowManager.isMinimized()) return;
        final position = await windowManager.getPosition();
        if (!mounted) return;
        ref.read(sharedPreferencesProvider).whenData((prefs) {
          if (!mounted) return;
          unawaited(
            WindowPlacementStorage(prefs).saveWindowPosition(position),
          );
        });
      },
    );
  }

  void _checkDayRollover() {
    scheduleMicrotask(() {
      if (!mounted) return;
      ref.read(currentDayProvider.notifier).check();
    });
  }

  void _watchDayRollover() {
    _checkDayRollover();
    _lifecycleListener = AppLifecycleListener(
      onResume: _checkDayRollover,
      onExitRequested: _onExitRequested,
    );
    _router.routerDelegate.addListener(_checkDayRollover);
  }

  Future<AppExitResponse> _onExitRequested() async {
    await ref
        .read(playbackProvider.notifier)
        .reportExit()
        .timeout(const Duration(seconds: 3), onTimeout: () {});
    return AppExitResponse.exit;
  }

  void _maybeRestorePlayback() {
    if (_playbackRestoreStarted) return;
    _playbackRestoreStarted = true;
    unawaited(_restorePlaybackWhenAuthReady());
  }

  Future<void> _restorePlaybackWhenAuthReady() async {
    try {
      final authed = await ref.read(authProvider.future);
    } on Object catch (e) {
      return;
    }
    if (!mounted) return;
    final user = ref.read(currentUserProvider);
    final baseUrl = ref.read(baseUrlProvider);
    await ref.read(playbackProvider.notifier).tryRestore();
  }

  @override
  void didChangeMetrics() {
    if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
      _resizeTimer?.cancel();
      _resizeTimer = Timer(
        const Duration(seconds: 2),
        () async {
          _resizeTimer = null;
          if (supportsWindowFullscreen && await windowManager.isFullScreen()) {
            return;
          }
          ref.read(sharedPreferencesProvider).whenData((prefs) {
            if (!mounted) return;
            unawaited(
              WindowPlacementStorage(prefs).saveWindowSize(context.size!),
            );
          });
        },
      );
    }
  }

  void initRoutes() {
    _router = GoRouter(
      initialLocation: '/',
      navigatorKey: _rootNavigatorKey,
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: widget.screenFactory.initialPage,
        ),
        GoRoute(
          path: Routes.login.path,
          name: Routes.login.name,
          pageBuilder: widget.screenFactory.loginPage,
        ),
        GoRoute(
          path: Routes.addServer.path,
          name: Routes.addServer.name,
          pageBuilder: widget.screenFactory.addServerPage,
        ),
        GoRoute(
          path: Routes.profiles.path,
          name: Routes.profiles.name,
          pageBuilder: widget.screenFactory.profilesPage,
        ),
        GoRoute(
          path: Routes.library.path,
          name: Routes.library.name,
          pageBuilder: widget.screenFactory.libraryPage,
        ),
        GoRoute(
          path: Routes.nowPlaying.path,
          name: Routes.nowPlaying.name,
          parentNavigatorKey: _rootNavigatorKey,
          pageBuilder: widget.screenFactory.nowPlayingPage,
        ),
        StatefulShellRoute.indexedStack(
          pageBuilder: widget.screenFactory.mainPage,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.home.path,
                  name: Routes.home.name,
                  pageBuilder: widget.screenFactory.homePage,
                  routes: [
                    GoRoute(
                      path: Routes.homeAlbum.path,
                      name: Routes.homeAlbum.name,
                      pageBuilder: widget.screenFactory.albumPage,
                    ),
                    GoRoute(
                      path: Routes.homeArtist.path,
                      name: Routes.homeArtist.name,
                      pageBuilder: widget.screenFactory.artistPage,
                    ),
                    GoRoute(
                      path: Routes.homeCatalogArtist.path,
                      name: Routes.homeCatalogArtist.name,
                      pageBuilder: widget.screenFactory.catalogArtistPage,
                    ),
                    GoRoute(
                      path: Routes.homeCatalogAlbum.path,
                      name: Routes.homeCatalogAlbum.name,
                      pageBuilder: widget.screenFactory.catalogAlbumPage,
                    ),
                    GoRoute(
                      path: Routes.homePlaylist.path,
                      name: Routes.homePlaylist.name,
                      pageBuilder: widget.screenFactory.playlistPage,
                    ),
                    GoRoute(
                      path: Routes.homeGenre.path,
                      name: Routes.homeGenre.name,
                      pageBuilder: widget.screenFactory.genrePage,
                    ),
                    GoRoute(
                      path: Routes.homeGeneratedPlaylist.path,
                      name: Routes.homeGeneratedPlaylist.name,
                      pageBuilder: widget.screenFactory.generatedPlaylistPage,
                    ),
                    GoRoute(
                      path: Routes.homeInstantMix.path,
                      name: Routes.homeInstantMix.name,
                      pageBuilder: widget.screenFactory.instantMixPage,
                    ),
                    GoRoute(
                      path: Routes.homeOnRepeat.path,
                      name: Routes.homeOnRepeat.name,
                      pageBuilder: widget.screenFactory.onRepeatPage,
                    ),
                    GoRoute(
                      path: Routes.homeFavourites.path,
                      name: Routes.homeFavourites.name,
                      pageBuilder: widget.screenFactory.favouritesPage,
                      routes: [
                        GoRoute(
                          path: Routes.homeFavouriteSongs.path,
                          name: Routes.homeFavouriteSongs.name,
                          pageBuilder: widget.screenFactory.favouriteSongsPage,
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
                  pageBuilder: widget.screenFactory.browsePage,
                  routes: [
                    GoRoute(
                      path: Routes.album.path,
                      name: Routes.album.name,
                      pageBuilder: widget.screenFactory.albumPage,
                    ),
                    GoRoute(
                      path: Routes.artist.path,
                      name: Routes.artist.name,
                      pageBuilder: widget.screenFactory.artistPage,
                    ),
                    GoRoute(
                      path: Routes.catalogArtist.path,
                      name: Routes.catalogArtist.name,
                      pageBuilder: widget.screenFactory.catalogArtistPage,
                    ),
                    GoRoute(
                      path: Routes.catalogAlbum.path,
                      name: Routes.catalogAlbum.name,
                      pageBuilder: widget.screenFactory.catalogAlbumPage,
                    ),
                    GoRoute(
                      path: Routes.playlist.path,
                      name: Routes.playlist.name,
                      pageBuilder: widget.screenFactory.playlistPage,
                    ),
                    GoRoute(
                      path: Routes.genre.path,
                      name: Routes.genre.name,
                      pageBuilder: widget.screenFactory.genrePage,
                    ),
                    GoRoute(
                      path: Routes.instantMix.path,
                      name: Routes.instantMix.name,
                      pageBuilder: widget.screenFactory.instantMixPage,
                    ),
                    GoRoute(
                      path: Routes.searchResults.path,
                      name: Routes.searchResults.name,
                      pageBuilder: widget.screenFactory.searchResultsPage,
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
                  pageBuilder: widget.screenFactory.settingsPage,
                  routes: [
                    GoRoute(
                      path: Routes.settingsSection.path,
                      name: Routes.settingsSection.name,
                      pageBuilder: widget.screenFactory.settingsSectionPage,
                    ),
                    GoRoute(
                      path: Routes.palette.path,
                      name: Routes.palette.name,
                      pageBuilder: widget.screenFactory.palettePage,
                    ),
                    GoRoute(
                      path: Routes.queueCache.path,
                      name: Routes.queueCache.name,
                      pageBuilder: widget.screenFactory.queueCachePage,
                    ),
                    GoRoute(
                      path: Routes.devQueues.path,
                      name: Routes.devQueues.name,
                      pageBuilder: widget.screenFactory.devQueuesPage,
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
                  pageBuilder: widget.screenFactory.downloadsPage,
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: Routes.support.path,
                  name: Routes.support.name,
                  pageBuilder: widget.screenFactory.supportPage,
                ),
              ],
            ),
          ],
        ),
      ],
      redirect: (context, router) async {
        final authenticated = _authState.value;
        final location = router.matchedLocation;
        final loginRoute = Routes.login.path;
        if (authenticated == null) return '/'; // If auth state is unknown
        if (!authenticated && location != loginRoute) return loginRoute;
        if (authenticated &&
            _profilePending.value &&
            location != Routes.profiles.path &&
            location != Routes.addServer.path) {
          return Routes.profiles.path;
        }
        if (authenticated && (location == loginRoute || location == '/')) {
          final initialRoute = widget.initialRoute ?? '/';
          if (initialRoute != '/' && initialRoute != loginRoute) {
            return initialRoute;
          } else if (_selectedLibrary != null) {
            return switch (ref.read(defaultStartPageProvider)) {
              StartPage.home => Routes.home.path,
              StartPage.browse => Routes.browse.path,
            };
          } else {
            return Routes.library.path;
          }
        }

        return null;
      },
      refreshListenable: Listenable.merge([_authState, _profilePending]),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..listen(authProvider, (previous, next) {
        if (next.hasError) {
          _authState.value = false;
        } else {
          _authState.value = next.value;
        }
      })
      ..listen(
        profilePickerPendingProvider,
        (_, pending) => _profilePending.value = pending,
      )
      ..listen(currentLibraryProvider, (previous, next) {
        _selectedLibrary = next.valueOrNull;
        if (next.valueOrNull != null) {
          _maybeRestorePlayback();
        }
      })
      ..listen(forwardCacheProvider, (_, _) {})
      ..listen(infinitePlayProvider, (_, _) {})
      ..listen(downloadSyncProvider, (_, _) {})
      ..listen(smartPlaylistPrefetchProvider, (_, _) {})
      ..listen(castFailureProvider, (previous, next) {
        if (next == null) return;
        _scaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(
            content: Text(next.message),
            duration: const Duration(seconds: 8),
          ),
        );
        ref.read(castFailureProvider.notifier).clear();
      });

    return MaterialApp.router(
      scaffoldMessengerKey: _scaffoldMessengerKey,
      theme: Themes.of(
        ref.watch(colorThemeProvider),
        font: ref.watch(appFontProvider),
        tv: TvMode.isTv,
      ),
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        DefaultWidgetsLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
        DefaultCupertinoLocalizations.delegate,
        S.delegate,
      ],
      supportedLocales: S.delegate.supportedLocales,
      routerConfig: _router,
      builder: (context, child) {
        final theme = Theme.of(context);

        SystemChrome.setSystemUIOverlayStyle(
          switch (theme.brightness) {
            Brightness.dark => SystemUiOverlayStyle.light,
            Brightness.light => SystemUiOverlayStyle.dark,
          },
        );

        final content = PlaybackKeyboardShortcuts(
          child: supportsLandscapePlayer
              ? LandscapePlayerScope(child: child!)
              : child!,
        );
        final body = switch (Platform.operatingSystem) {
          'linux' || 'macos' || 'windows' => BackInput(
            onBack: () => unawaited(_router.routerDelegate.popRoute()),
            keys: TvMode.isTv ? BackInput.tvKeys : const {},
            buttons: TvMode.isTv
                ? BackInput.tvButtons
                : BackInput.desktopButtons,
            child: TvMode.isTv
                ? content
                : CompanionDropTarget(
                    dialogContext: () => _rootNavigatorKey.currentContext,
                    child: content,
                  ),
          ),
          _ => content,
        };
        final showVolumeHud = ref.watch(usesSystemVolumeProvider) || kDebugMode;
        if (!showVolumeHud && !TvMode.isTv) return body;
        final layers = Stack(
          children: [
            Positioned.fill(child: body),
            if (TvMode.isTv) const KeepScreenAwake(force: true),
            if (showVolumeHud) const Positioned.fill(child: VolumeHud()),
          ],
        );
        return TvMode.isTv ? TvDesignScale(child: layers) : layers;
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_tracksWindowPlacement) windowManager.removeListener(this);
    _closeBehavior?.dispose();
    _router.routerDelegate.removeListener(_checkDayRollover);
    _lifecycleListener?.dispose();
    _resizeTimer?.cancel();
    _moveTimer?.cancel();
    _authState.dispose();
    _profilePending.dispose();
    super.dispose();
  }
}
