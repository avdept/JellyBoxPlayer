import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/domain/models/models.dart' show LibraryItem;
import 'package:jplayer/src/presentation/shell/companion_import.dart';
import 'package:jplayer/src/presentation/skin/destination.dart';

export 'package:jplayer/src/presentation/skin/destination.dart';

const defaultSkinId = 'classic';

abstract class Skin {
  const Skin();

  String get id;

  String get label;

  ThemeData theme(WidgetRef ref);

  SkinNavigator get navigator;

  GoRouter createRouter(SkinHost host);

  Widget wrapApp(Widget child) => child;

  Widget? get volumeHud => null;

  CompanionUi? get companionUi => null;
}

typedef SkinRedirect =
    FutureOr<String?> Function(
      BuildContext context,
      GoRouterState state, {
      required String Function() start,
    });

class SkinHost {
  const SkinHost({
    required this.navigatorKey,
    required this.setupRoutes,
    required this.redirect,
    required this.refresh,
    required this.ref,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final WidgetRef ref;
  final List<RouteBase> setupRoutes;
  final SkinRedirect redirect;
  final Listenable refresh;
}

abstract class SkinNavigator {
  const SkinNavigator();

  bool canOpen(Destination destination) => switch (destination) {
    ProfilesDestination() ||
    LibraryPickerDestination() ||
    LoginDestination() ||
    AddServerDestination() => true,
    _ => hasPage(destination),
  };

  void open(
    BuildContext context,
    Destination destination, {
    bool jump = false,
  }) {
    switch (destination) {
      case ProfilesDestination():
        context.go(Routes.profiles.path);
      case LibraryPickerDestination():
        context.go(Routes.library.path);
      case LoginDestination():
        context.go(Routes.login.path);
      case AddServerDestination(:final prefill):
        unawaited(context.pushNamed(Routes.addServer.name, extra: prefill));
      default:
        if (hasPage(destination)) {
          openPage(context, destination, jump: jump);
        }
    }
  }

  @protected
  bool hasPage(Destination destination);

  @protected
  void openPage(
    BuildContext context,
    Destination destination, {
    required bool jump,
  });
}

final activeSkinProvider = Provider<Skin>(
  (ref) => throw StateError('activeSkinProvider must be overridden'),
);

final skinChoicesProvider = Provider<Map<String, String>>((ref) => const {});

extension SkinNavigation on BuildContext {
  SkinNavigator get skinNavigator => ProviderScope.containerOf(
    this,
    listen: false,
  ).read(activeSkinProvider).navigator;

  bool canOpen(Destination destination) => skinNavigator.canOpen(destination);

  void open(Destination destination, {bool jump = false}) =>
      skinNavigator.open(this, destination, jump: jump);
}

LibraryItem itemExtra(GoRouterState state, String key) {
  final value = (state.extra! as Map<String, dynamic>)[key];
  return value is LibraryItem
      ? value
      : LibraryItem.fromJson(value as Map<String, dynamic>);
}

LocalKey itemPageKey(GoRouterState state, String kind, LibraryItem item) =>
    ValueKey('${state.pageKey.value}:$kind:${item.id}');
