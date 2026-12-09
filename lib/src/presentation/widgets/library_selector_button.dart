import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/providers/server_capabilities_provider.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/storages/account_store.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/rail_collapse_animation.dart';
import 'package:jplayer/src/presentation/widgets/server_accounts.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

@immutable
sealed class _Choice {
  const _Choice();
}

final class _Server extends _Choice {
  const _Server(this.account, {this.header = false});

  final AccountKey account;
  final bool header;

  @override
  bool operator ==(Object other) =>
      other is _Server && other.account == account && other.header == header;

  @override
  int get hashCode => Object.hash(account, header);
}

final class _Library extends _Choice {
  const _Library(this.account, this.library);

  final AccountKey account;
  final LibraryItem? library;

  @override
  bool operator ==(Object other) =>
      other is _Library &&
      other.account == account &&
      other.library?.id == library?.id;

  @override
  int get hashCode => Object.hash(account, library?.id);
}

final class _AddServer extends _Choice {
  const _AddServer();

  @override
  bool operator ==(Object other) => other is _AddServer;

  @override
  int get hashCode => 0;
}

class LibrarySelectorButton extends ConsumerWidget {
  const LibrarySelectorButton({
    required this.size,
    this.showName = false,
    this.maxNameWidth = 180,
    this.collapsible = false,
    super.key,
  });

  final double size;
  final bool showName;
  final double maxNameWidth;
  final bool collapsible;

  Widget _avatar(
    WidgetRef ref,
    ThemeData theme,
    LibraryItem? library,
    double size,
  ) {
    final image = (library != null)
        ? ref.read(imageServiceProvider).itemImageOrNull(library)
        : null;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: theme.colorScheme.surface,
      backgroundImage: image,
      child: image == null ? Icon(Icons.library_music, size: size / 2) : null,
    );
  }

  Widget _customButton(WidgetRef ref, ThemeData theme, LibraryItem? library) {
    final avatar = _avatar(ref, theme, library, size);
    final name = library?.name;
    if (!showName || name == null || name.isEmpty) return avatar;

    final label = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxNameWidth),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: size >= 40 ? 18 : 16,
          fontWeight: FontWeight.w500,
          height: 1.2,
          color: theme.colorScheme.onPrimary,
        ),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        if (collapsible)
          Flexible(
            child: CollapsibleLabel(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: label,
              ),
            ),
          )
        else ...[
          const SizedBox(width: 10),
          label,
        ],
      ],
    );
  }

  List<AppDropdownEntry<_Choice>> _activeEntries(
    WidgetRef ref,
    ThemeData theme,
    AccountKey active,
    List<LibraryItem> libraries,
  ) {
    final multi =
        libraries.length > 1 && ref.watch(multiLibrarySelectionProvider);
    return [
      for (final lib in LibrarySelection.choices(
        libraries,
        includeAll: ref.watch(settingProvider(AppSetting.allLibrariesChoice)),
      ))
        AppDropdownEntry(
          value: _Library(active, lib),
          label: lib.name,
          leadingBuilder: (color) => _avatar(ref, theme, lib, 28),
          trailingBuilder: multi && lib.id != LibrarySelection.allLibrariesId
              ? (color) => _LibraryCheckbox(
                  library: lib,
                  libraries: libraries,
                  color: color,
                )
              : null,
        ),
    ];
  }

  List<AppDropdownEntry<_Choice>> _otherEntries(
    WidgetRef ref,
    ThemeData theme,
    ServerAccount account,
  ) {
    if (account.needsReauth) {
      return [
        AppDropdownEntry(
          value: _Server(account.key),
          label: 'Sign in again',
          leadingBuilder: (color) => Icon(Icons.login, size: 20, color: color),
        ),
      ];
    }
    final fetched = ref
        .watch(accountLibrariesProvider(account.key))
        .valueOrNull;
    final known = fetched == null || fetched.isEmpty
        ? account.libraries
        : fetched;
    final libraries = known.isNotEmpty
        ? known
        : [
            if (account.libraryId case final id?)
              SavedLibrary(
                id: id,
                name: account.libraryName ?? '',
                path: account.libraryPath,
              ),
          ];
    if (libraries.isEmpty) {
      return [
        AppDropdownEntry(
          value: _Server(account.key),
          label: 'Open',
          leadingBuilder: (color) =>
              Icon(Icons.dns_outlined, size: 20, color: color),
        ),
      ];
    }
    return [
      for (final lib in libraries)
        AppDropdownEntry(
          value: _Library(account.key, lib.toItem()),
          label: lib.name,
          leadingBuilder: (color) => _savedAvatar(theme, lib, 28),
        ),
    ];
  }

  Widget _savedAvatar(ThemeData theme, SavedLibrary library, double size) {
    final url = library.imageUrl;
    final image = url == null
        ? null
        : CachedNetworkImageProvider(
            url,
            cacheKey: library.imageKey,
            cacheManager: ArtworkCache.instance,
          );
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: theme.colorScheme.surface,
      backgroundImage: image,
      onBackgroundImageError: image == null ? null : (_, _) {},
      child: image == null ? Icon(Icons.library_music, size: size / 2) : null,
    );
  }

  Widget _logoutButton(
    BuildContext context,
    WidgetRef ref,
    ServerAccount account,
    Color color,
  ) => Builder(
    builder: (menuContext) => IconButton(
      onPressed: () {
        Navigator.of(menuContext).pop();
        unawaited(confirmRemoveAccount(context, ref, account));
      },
      tooltip: 'Log out of ${account.displayName}',
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      iconSize: 16,
      icon: Icon(Icons.logout, color: color),
    ),
  );

  void _onChanged(
    BuildContext context,
    WidgetRef ref,
    _Choice choice,
    AccountKey active,
  ) {
    switch (choice) {
      case _Library(:final account, :final library?) when account == active:
        unawaited(
          ref.read(currentLibraryProvider.notifier).setLibrary(library),
        );
      case _Library(:final account, :final library):
        unawaited(
          ref.read(authProvider.notifier).switchTo(account, library: library),
        );
      case _Server(:final account, header: false):
        unawaited(ref.read(authProvider.notifier).switchTo(account));
      case _Server():
        break;
      case _AddServer():
        unawaited(context.push(Routes.addServer.path));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final current = ref.watch(currentLibraryProvider).valueOrNull;
    final libraries =
        ref.watch(librariesProvider).valueOrNull ?? const <LibraryItem>[];
    final multiUser = ref.watch(settingProvider(AppSetting.multiUser));
    final accounts = multiUser
        ? ref.watch(activeProfileAccountsProvider)
        : ref.watch(accountsProvider);
    final active = (
      serverId: ref.watch(currentServerIdProvider) ?? '',
      userId: ref.watch(currentAccountUserIdProvider) ?? '',
    );
    bool sharesServer(ServerAccount account) => accounts.any(
      (other) =>
          other.serverId == account.serverId && other.userId != account.userId,
    );

    // The library restored from prefs carries no imageTags, so resolve the
    // full DTO from librariesProvider (by id) to show the real cover image.
    final selected = LibrarySelection.choices(
      libraries,
      includeAll: true,
    ).firstWhereOrNull((l) => l.id == current?.id);

    final entries = <AppDropdownEntry<_Choice>>[
      if (accounts.length < 2)
        ..._activeEntries(ref, theme, active, libraries)
      else
        for (final account in accounts) ...[
          AppDropdownEntry.header(
            value: _Server(account.key, header: true),
            label: sharesServer(account) && account.userName != null
                ? '${account.displayName} · ${account.userName}'
                : account.displayName,
            leadingBuilder: (_) => ServerLogo(account: account),
            trailingBuilder: (color) =>
                _logoutButton(context, ref, account, color),
          ),
          if (account.key == active)
            ..._activeEntries(ref, theme, active, libraries)
          else
            ..._otherEntries(ref, theme, account),
        ],
      AppDropdownEntry(
        value: const _AddServer(),
        label: 'Add server',
        leadingBuilder: (color) => Icon(Icons.add, size: 20, color: color),
      ),
    ];
    final value = _Library(active, selected);

    return AppDropdown<_Choice>(
      width: 240,
      value: entries.any((entry) => entry.value == value) ? value : null,
      buttonBuilder: (isOpened) =>
          _customButton(ref, theme, selected ?? current),
      onChanged: (choice) => _onChanged(context, ref, choice, active),
      entries: entries,
    );
  }
}

class _LibraryCheckbox extends ConsumerWidget {
  const _LibraryCheckbox({
    required this.library,
    required this.libraries,
    required this.color,
  });

  final LibraryItem library;
  final List<LibraryItem> libraries;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(currentLibraryProvider).valueOrNull;
    final chosen = LibrarySelection.chosenIds(current, libraries);
    final checked = chosen.contains(library.id);
    return Checkbox(
      value: checked,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: color, width: 1.5),
      onChanged: checked && chosen.length == 1
          ? null
          : (_) {
              final next = LibrarySelection.toggled(
                current,
                library.id,
                libraries,
              );
              if (next == null) return;
              unawaited(
                ref.read(currentLibraryProvider.notifier).setLibrary(next),
              );
            },
    );
  }
}
