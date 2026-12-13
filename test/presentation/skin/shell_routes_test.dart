import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/skin/shell_routes.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';

void main() {
  const mix = LibraryItem(id: 'mix', name: 'Mix', kind: ItemKind.playlist);

  GoRoute page(Routes route, {List<RouteBase> routes = const []}) => GoRoute(
    path: route.path,
    name: route.name,
    builder: (_, _) => Text(route.name),
    routes: routes,
  );

  Future<(GoRouter, GlobalKey<NavigatorState>)> pumpRouter(
    WidgetTester tester,
  ) async {
    final rootKey = GlobalKey<NavigatorState>();
    final router = GoRouter(
      navigatorKey: rootKey,
      initialLocation: Routes.home.path,
      routes: [
        page(Routes.home, routes: [page(Routes.homeInstantMix)]),
        page(Routes.browse, routes: [page(Routes.instantMix)]),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    return (router, rootKey);
  }

  String location(GoRouter router) =>
      router.routerDelegate.currentConfiguration.last.matchedLocation;

  testWidgets('a jump to a mix works from the root navigator', (tester) async {
    final (router, rootKey) = await pumpRouter(tester);

    openShellDestination(
      rootKey.currentContext!,
      const InstantMixDestination(mix),
      jump: true,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(location(router), '/browse/instant-mix');
  });

  testWidgets('a mix opened from home stays in the home branch', (
    tester,
  ) async {
    final (router, _) = await pumpRouter(tester);

    openShellDestination(
      tester.element(find.text(Routes.home.name)),
      const InstantMixDestination(mix),
    );
    await tester.pumpAndSettle();

    expect(location(router), '/home/instant-mix');
  });
}
