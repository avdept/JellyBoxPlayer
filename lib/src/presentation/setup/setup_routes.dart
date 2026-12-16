import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/presentation/screen_factory.dart';
import 'package:jplayer/src/presentation/tv/tv_screen_factory.dart';

List<RouteBase> setupRoutes({required bool tv}) {
  const classic = ScreenFactory();
  final pages = tv ? const TvScreenFactory() : classic;
  GoRouterPageBuilder themed(GoRouterPageBuilder build) =>
      tv ? build : (context, state) => _classicTheme(build(context, state));
  return [
    GoRoute(path: '/', pageBuilder: themed(pages.initialPage)),
    GoRoute(
      path: Routes.login.path,
      name: Routes.login.name,
      pageBuilder: themed(classic.loginPage),
    ),
    GoRoute(
      path: Routes.addServer.path,
      name: Routes.addServer.name,
      pageBuilder: themed(classic.addServerPage),
    ),
    GoRoute(
      path: Routes.profiles.path,
      name: Routes.profiles.name,
      pageBuilder: themed(pages.profilesPage),
    ),
    GoRoute(
      path: Routes.library.path,
      name: Routes.library.name,
      pageBuilder: themed(pages.libraryPage),
    ),
  ];
}

Page<void> _classicTheme(Page<void> page) => switch (page) {
  CupertinoPage(:final key, :final child) => CupertinoPage(
    key: key,
    child: _ClassicTheme(child: child),
  ),
  NoTransitionPage(:final key, :final child) => NoTransitionPage(
    key: key,
    child: _ClassicTheme(child: child),
  ),
  _ => page,
};

class _ClassicTheme extends ConsumerWidget {
  const _ClassicTheme({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      Theme(data: const ScreenFactory().theme(ref), child: child);
}
