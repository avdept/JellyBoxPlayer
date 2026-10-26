import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/config/routes.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/presentation/shell/library_switcher.dart';
import 'package:jplayer/src/presentation/widgets/app_dropdown.dart';
import 'package:jplayer/src/presentation/widgets/rail_collapse_animation.dart';
import 'package:jplayer/src/presentation/widgets/server_accounts.dart';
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
    LibrarySwitcher switcher,
    LibraryGroup group,
  ) => [
    for (final lib in group.libraries)
      AppDropdownEntry(
        value: _Library(switcher.active, lib),
        label: lib.name,
        leadingBuilder: (color) => _avatar(ref, theme, lib, 28),
        trailingBuilder:
            switcher.multiSelect && lib.id != LibrarySelection.allLibrariesId
            ? (color) => _LibraryCheckbox(
                library: lib,
                libraries: switcher.libraries,
                color: color,
              )
            : null,
      ),
  ];

  List<AppDropdownEntry<_Choice>> _otherEntries(
    ThemeData theme,
    ServerAccount account,
    List<SavedLibrary> libraries,
  ) {
    if (account.needsReauth) {
      return [
        AppDropdownEntry(
          value: _Server(account.key),
          label: S.current.signInAgain,
          leadingBuilder: (color) => Icon(Icons.login, size: 20, color: color),
        ),
      ];
    }
    if (libraries.isEmpty) {
      return [
        AppDropdownEntry(
          value: _Server(account.key),
          label: S.current.open,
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
      tooltip: S.of(context).logOutOfServer(account.displayName),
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
        selectLibrary(ref, library);
      case _Library(:final account, :final library):
        switchAccount(ref, account, library: library);
      case _Server(:final account, header: false):
        switchAccount(ref, account);
      case _Server():
        break;
      case _AddServer():
        unawaited(context.push(Routes.addServer.path));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final switcher = librarySwitcher(ref);
    final active = switcher.active;

    final entries = <AppDropdownEntry<_Choice>>[
      for (final group in switcher.groups) ...[
        if (group.account case final account?)
          AppDropdownEntry.header(
            value: _Server(account.key, header: true),
            label: group.title ?? account.displayName,
            leadingBuilder: (_) => ServerLogo(account: account),
            trailingBuilder: (color) =>
                _logoutButton(context, ref, account, color),
          ),
        if (group.isActive)
          ..._activeEntries(ref, theme, switcher, group)
        else
          ..._otherEntries(theme, group.account!, group.saved),
      ],
      AppDropdownEntry(
        value: const _AddServer(),
        label: S.of(context).addServer,
        leadingBuilder: (color) => Icon(Icons.add, size: 20, color: color),
      ),
    ];
    final value = _Library(active, switcher.selected);

    return AppDropdown<_Choice>(
      width: 240,
      value: entries.any((entry) => entry.value == value) ? value : null,
      buttonBuilder: (isOpened) => _customButton(ref, theme, switcher.shown),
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
    final check = libraryCheck(ref, library, libraries);
    return Checkbox(
      value: check.checked,
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: BorderSide(color: color, width: 1.5),
      onChanged: check.toggle == null ? null : (_) => check.toggle!(),
    );
  }
}
