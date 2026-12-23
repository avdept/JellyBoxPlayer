import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

typedef LibraryGroup = ({
  ServerAccount? account,
  String? title,
  bool isActive,
  List<LibraryItem> libraries,
  List<SavedLibrary> saved,
});

typedef LibrarySwitcher = ({
  AccountKey active,
  LibraryItem? shown,
  LibraryItem? selected,
  List<LibraryItem> libraries,
  bool multiSelect,
  List<LibraryGroup> groups,
});

typedef _Reader = T Function<T>(ProviderListenable<T> provider);

LibrarySwitcher librarySwitcher(WidgetRef ref) => _librarySwitcher(ref.watch);

LibrarySwitcher librarySwitcherNow(WidgetRef ref) => _librarySwitcher(ref.read);

LibrarySwitcher _librarySwitcher(_Reader watch) {
  final current = watch(currentLibraryProvider).valueOrNull;
  final libraries =
      watch(librariesProvider).valueOrNull ?? const <LibraryItem>[];
  final multiUser = watch(settingProvider(AppSetting.multiUser));
  final accounts = multiUser
      ? watch(activeProfileAccountsProvider)
      : watch(accountsProvider);
  final active = (
    serverId: watch(currentServerIdProvider) ?? '',
    userId: watch(currentAccountUserIdProvider) ?? '',
  );
  bool sharesServer(ServerAccount account) => accounts.any(
    (other) =>
        other.serverId == account.serverId && other.userId != account.userId,
  );

  final selected = LibrarySelection.choices(
    libraries,
    includeAll: true,
  ).firstWhereOrNull((library) => library.id == current?.id);

  List<LibraryItem> activeChoices() => LibrarySelection.choices(
    libraries,
    includeAll: watch(settingProvider(AppSetting.allLibrariesChoice)),
  );

  return (
    active: active,
    shown: selected ?? current,
    selected: selected,
    libraries: libraries,
    multiSelect: libraries.length > 1 && watch(multiLibrarySelectionProvider),
    groups: [
      if (accounts.length < 2)
        (
          account: null,
          title: null,
          isActive: true,
          libraries: activeChoices(),
          saved: const [],
        )
      else
        for (final account in accounts)
          (
            account: account,
            title: sharesServer(account) && account.userName != null
                ? '${account.displayName} · ${account.userName}'
                : account.displayName,
            isActive: account.key == active,
            libraries: account.key == active ? activeChoices() : const [],
            saved: account.key == active || account.needsReauth
                ? const []
                : _savedLibraries(watch, account),
          ),
    ],
  );
}

List<SavedLibrary> _savedLibraries(_Reader watch, ServerAccount account) {
  final fetched = watch(accountLibrariesProvider(account.key)).valueOrNull;
  final known = fetched == null || fetched.isEmpty
      ? account.libraries
      : fetched;
  if (known.isNotEmpty) return known;
  return [
    if (account.libraryId case final id?)
      SavedLibrary(
        id: id,
        name: account.libraryName ?? '',
        path: account.libraryPath,
      ),
  ];
}

void selectLibrary(WidgetRef ref, LibraryItem library) => unawaited(
  ref.read(currentLibraryProvider.notifier).setLibrary(library),
);

void switchAccount(WidgetRef ref, AccountKey account, {LibraryItem? library}) =>
    unawaited(
      ref.read(authProvider.notifier).switchTo(account, library: library),
    );

({bool checked, VoidCallback? toggle}) libraryCheck(
  WidgetRef ref,
  LibraryItem library,
  List<LibraryItem> libraries,
) {
  final current = ref.watch(currentLibraryProvider).valueOrNull;
  final chosen = LibrarySelection.chosenIds(current, libraries);
  final checked = chosen.contains(library.id);
  return (
    checked: checked,
    toggle: checked && chosen.length == 1
        ? null
        : () {
            final next = LibrarySelection.toggled(
              current,
              library.id,
              libraries,
            );
            if (next != null) selectLibrary(ref, next);
          },
  );
}
