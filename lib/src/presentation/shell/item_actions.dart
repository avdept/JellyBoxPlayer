import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/j_player_icons.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/domain/library/metadata_links.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/playlist_covers_provider.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/domain/providers/smart_playlists_provider.dart';
import 'package:jplayer/src/presentation/skin/skin.dart';
import 'package:jplayer/src/presentation/utils/device_type.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:url_launcher/url_launcher.dart';

enum ContextMenuScope { browse, albumPage, playlistPage, nowPlaying, queue }

enum ContextMenuEntry {
  play,
  resume,
  finishedListening,
  addToPlaylist,
  playNext,
  addToQueue,
  instantMix,
  genreMix,
  download,
  like,
  goToArtist,
  goToAlbum,
  metadataLinks,
  removeFromQueue,
  removeFromPlaylist,
  deletePlaylist,
  removeMix,
  addToLidarr,
  preview,
  pin,
  editCover,
  editSmartRules,
  saveSmartAsPlaylist,
  deleteSmartPlaylist,
  liveCover,
}

const contextMenuLayout =
    <ItemKind, Map<ContextMenuScope, List<ContextMenuEntry>>>{
      ItemKind.song: {
        ContextMenuScope.browse: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.albumPage: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.playlistPage: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.nowPlaying: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
        ContextMenuScope.queue: [
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.goToAlbum,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.album: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.finishedListening,
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.playNext,
          ContextMenuEntry.addToQueue,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.goToArtist,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.artist: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.finishedListening,
          ContextMenuEntry.instantMix,
          ContextMenuEntry.addToPlaylist,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.metadataLinks,
        ],
      },
      ItemKind.playlist: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.resume,
          ContextMenuEntry.finishedListening,
          ContextMenuEntry.download,
          ContextMenuEntry.like,
          ContextMenuEntry.pin,
          ContextMenuEntry.editCover,
          ContextMenuEntry.editSmartRules,
          ContextMenuEntry.saveSmartAsPlaylist,
          ContextMenuEntry.removeMix,
          ContextMenuEntry.deleteSmartPlaylist,
        ],
      },
      ItemKind.genre: {
        ContextMenuScope.browse: [
          ContextMenuEntry.play,
          ContextMenuEntry.genreMix,
        ],
      },
    };

List<ContextMenuEntry> contextMenuEntries(
  LibraryItem item,
  ContextMenuScope scope,
) => contextMenuLayout[item.kind]?[scope] ?? const [];

sealed class ItemActionIcon {
  const ItemActionIcon();
}

final class ItemGlyph extends ItemActionIcon {
  const ItemGlyph(this.icon);

  final IconData icon;
}

final class ItemSvg extends ItemActionIcon {
  const ItemSvg(this.asset);

  final String asset;
}

typedef ItemActionLook = ({ItemActionIcon icon, String label});

class ItemAction {
  const ItemAction({
    required this.entry,
    required this.icon,
    required this.label,
    this.liveLook,
    this.run,
    this.children = const [],
  });

  ItemAction.live({
    required this.entry,
    required ItemActionLook look,
    required ItemActionLook Function(WidgetRef ref) this.liveLook,
    this.run,
  }) : icon = look.icon,
       label = look.label,
       children = const [];

  final ContextMenuEntry entry;
  final ItemActionIcon icon;
  final String label;
  final ItemActionLook Function(WidgetRef ref)? liveLook;
  final Future<void> Function()? run;
  final List<ItemAction> children;
}

typedef ItemPlaylistDialog =
    Future<void> Function(
      BuildContext context,
      WidgetRef ref,
      LibraryItem playlist,
    );

class ItemActionDialogs {
  const ItemActionDialogs({
    required this.notifier,
    this.pickPlaylist,
    this.addToPlaylists,
    this.editCover,
    this.editSmartRules,
    this.saveSmartAsPlaylist,
    this.deleteSmartPlaylist,
  });

  final void Function(String message) Function(BuildContext context) notifier;
  final Future<LibraryItem?> Function(BuildContext context)? pickPlaylist;
  final Future<void> Function(BuildContext context, LibraryItem item)?
  addToPlaylists;
  final Future<void> Function(BuildContext context, LibraryItem playlist)?
  editCover;
  final ItemPlaylistDialog? editSmartRules;
  final ItemPlaylistDialog? saveSmartAsPlaylist;
  final ItemPlaylistDialog? deleteSmartPlaylist;
}

Future<bool> resumeSetPlayback(WidgetRef ref, ResumePoint point) async {
  final playback = ref.read(playbackProvider);
  if (playback.sourceId == point.item.id && !playback.status.isStopped) {
    if (!playback.status.isPlaying) {
      await ref.read(playbackProvider.notifier).resume();
    }
    return true;
  }
  try {
    final result = await ref.read(setPlaybackProvider.notifier).resume(point);
    return result != SetPlaybackResult.empty;
  } on Object {
    return false;
  }
}

bool hasContextMenu(LibraryItem item, ContextMenuScope scope) =>
    contextMenuEntries(item, scope).isNotEmpty;

List<ItemAction> itemActions(
  BuildContext context,
  WidgetRef ref,
  LibraryItem item, {
  required ContextMenuScope scope,
  required ItemActionDialogs dialogs,
  Future<void> Function(LibraryItem item)? onLike,
  bool finishedListening = false,
}) {
  final isDesktop = DeviceType.fromScreenSize(
    MediaQuery.sizeOf(context),
  ).isDesktop;
  final rowHasLike =
      isDesktop &&
      item.kind == ItemKind.song &&
      scope != ContextMenuScope.nowPlaying;
  final canLike =
      item.kind != ItemKind.playlist ||
      ref.read(serverCapabilitiesProvider).playlistFavourites &&
          !EphemeralPlaylistId.isEphemeral(item.id);
  final actions = _ItemActions(context, ref, item, scope, dialogs);

  return [
    for (final entry in contextMenuEntries(item, scope))
      switch (entry) {
        ContextMenuEntry.play => actions.play(),
        ContextMenuEntry.resume => switch (ref.read(
          resumeOfferProvider(item.id),
        )) {
          final point? => actions.resume(point),
          null => null,
        },
        ContextMenuEntry.finishedListening =>
          finishedListening && ref.read(resumeOfferProvider(item.id)) != null
              ? actions.finishedListening()
              : null,
        ContextMenuEntry.addToPlaylist =>
          dialogs.pickPlaylist == null && dialogs.addToPlaylists == null
              ? null
              : actions.addToPlaylist(),
        ContextMenuEntry.playNext => actions.playNext(),
        ContextMenuEntry.addToQueue => actions.addToQueue(),
        ContextMenuEntry.instantMix => actions.instantMix(),
        ContextMenuEntry.genreMix => actions.genreMix(),
        ContextMenuEntry.download =>
          item.isRadioStream ||
                  (ref.read(smartPlaylistProvider(item.id))?.downloadable ==
                          false &&
                      ref.read(downloadBadgeProvider((item.kind, item.id))) ==
                          null)
              ? null
              : actions.download(),
        ContextMenuEntry.like =>
          onLike != null && !rowHasLike && canLike
              ? actions.like(onLike)
              : null,
        ContextMenuEntry.goToArtist =>
          item.effectiveArtists.isNotEmpty &&
                  context.canOpen(ArtistDestination(item))
              ? actions.goToArtist()
              : null,
        ContextMenuEntry.goToAlbum =>
          item.albumId != null && context.canOpen(AlbumDestination(item))
              ? actions.goToAlbum()
              : null,
        ContextMenuEntry.metadataLinks => actions.metadataLinks(),
        ContextMenuEntry.pin =>
          ref.read(settingProvider(AppSetting.pinsEnabled)) &&
                  PinsNotifier.canPin(item)
              ? actions.pin(isDesktop: isDesktop)
              : null,
        ContextMenuEntry.removeMix =>
          isInstantMixId(item.id) ? actions.removeMix() : null,
        ContextMenuEntry.editCover when dialogs.editCover == null => null,
        ContextMenuEntry.editCover =>
          PlaylistCoversNotifier.canCustomize(item.id)
              ? actions.editCover()
              : null,
        ContextMenuEntry.editSmartRules when dialogs.editSmartRules == null =>
          null,
        ContextMenuEntry.editSmartRules =>
          EphemeralPlaylistId.isSmart(item.id)
              ? actions.editSmartRules()
              : null,
        ContextMenuEntry.saveSmartAsPlaylist
            when dialogs.saveSmartAsPlaylist == null =>
          null,
        ContextMenuEntry.saveSmartAsPlaylist =>
          EphemeralPlaylistId.isSmart(item.id)
              ? actions.saveSmartAsPlaylist()
              : null,
        ContextMenuEntry.deleteSmartPlaylist
            when dialogs.deleteSmartPlaylist == null =>
          null,
        ContextMenuEntry.deleteSmartPlaylist =>
          EphemeralPlaylistId.isSmart(item.id)
              ? actions.deleteSmartPlaylist()
              : null,
        ContextMenuEntry.removeFromQueue ||
        ContextMenuEntry.removeFromPlaylist ||
        ContextMenuEntry.deletePlaylist ||
        ContextMenuEntry.addToLidarr ||
        ContextMenuEntry.preview ||
        ContextMenuEntry.liveCover => null,
      },
  ].nonNulls.toList();
}

class _ItemActions {
  _ItemActions(this.context, this.ref, this.item, this.scope, this.dialogs)
    : _say = dialogs.notifier(context);

  final BuildContext context;
  final WidgetRef ref;
  final LibraryItem item;
  final ContextMenuScope scope;
  final ItemActionDialogs dialogs;
  final void Function(String message) _say;

  bool get _mounted => context.mounted;

  bool get _insidePlayer =>
      scope == ContextMenuScope.nowPlaying || scope == ContextMenuScope.queue;

  bool get _isDesktop =>
      DeviceType.fromScreenSize(MediaQuery.sizeOf(context)).isDesktop;

  bool _guardOffline() {
    if (!ref.read(isOfflineProvider)) return false;
    _say(S.current.notAvailableOffline);
    return true;
  }

  void _navigate(Destination destination) {
    if (!_mounted || !context.canOpen(destination)) return;
    if (_insidePlayer) {
      final router = GoRouter.of(context).routerDelegate.navigatorKey;
      if (!_isDesktop) Navigator.of(context).pop();
      final target = router.currentContext;
      if (target != null && target.mounted) {
        target.open(destination, jump: true);
      }
    } else {
      context.open(destination);
    }
  }

  ItemAction play() => ItemAction(
    entry: ContextMenuEntry.play,
    icon: const ItemGlyph(Icons.play_arrow),
    label: switch (item.kind) {
      ItemKind.album => S.current.playAlbum,
      ItemKind.artist => S.current.playArtist,
      ItemKind.playlist =>
        isInstantMixId(item.id) ? S.current.playMix : S.current.playPlaylist,
      ItemKind.genre => S.current.playGenre,
      _ => S.current.play,
    },
    run: () async {
      final notifier = ref.read(setPlaybackProvider.notifier);
      final mix = isInstantMixId(item.id)
          ? ref.read(instantMixesProvider.notifier).byId(item.id)
          : null;
      try {
        final result = await switch (item.kind) {
          ItemKind.album => notifier.playAlbum(item),
          ItemKind.artist => notifier.playArtist(item),
          ItemKind.genre => notifier.playGenre(item),
          ItemKind.playlist when mix != null => notifier.playInstantMix(mix),
          ItemKind.playlist => notifier.playPlaylist(item),
          _ => Future.value(SetPlaybackResult.busy),
        };
        if (result == SetPlaybackResult.empty) {
          _say(S.current.nothingToPlayIn(item.name));
        }
      } on Object {
        _say(S.current.couldNotStartPlaying(item.name));
      }
    },
  );

  ItemAction resume(ResumePoint point) => ItemAction(
    entry: ContextMenuEntry.resume,
    icon: const ItemGlyph(Icons.play_circle_outline),
    label: S.current.resumeAtSong(point.songName),
    run: () async {
      if (!await resumeSetPlayback(ref, point)) {
        _say(S.current.nothingToResumeIn(point.item.name));
      }
    },
  );

  ItemAction finishedListening() => ItemAction(
    entry: ContextMenuEntry.finishedListening,
    icon: const ItemGlyph(Icons.check_circle_outline),
    label: S.current.finishedListening,
    run: () => ref.read(playbackProvider.notifier).finishResumePoint(item.id),
  );

  ItemAction addToPlaylist() => ItemAction(
    entry: ContextMenuEntry.addToPlaylist,
    icon: const ItemGlyph(CupertinoIcons.text_badge_plus),
    label: S.current.addToPlaylist,
    run: () async {
      if (_guardOffline()) return;
      if (dialogs.addToPlaylists case final add?) return add(context, item);
      final playlist = await dialogs.pickPlaylist!(context);
      if (playlist == null || !_mounted) return;
      final actions = ref.read(libraryActionsProvider);
      final List<List<LibraryItem>> batches;
      try {
        batches = await actions.playlistBatchesFor(item);
      } on Object {
        _say(S.current.couldNotAddToPlaylist(item.name));
        return;
      }
      final (:added, :failed) = await actions.addToPlaylist(playlist, batches);
      if (failed) {
        _say(S.current.couldNotAddToPlaylist(item.name));
        return;
      }
      if (added == 0) {
        _say(S.current.nothingToAddFrom(item.name));
        return;
      }
      _say(
        item.kind == ItemKind.song
            ? S.current.successfullyAddedToPlaylist
            : S.current.addedSongsToPlaylist(added),
      );
    },
  );

  ItemAction removeMix() => ItemAction(
    entry: ContextMenuEntry.removeMix,
    icon: const ItemGlyph(Icons.delete_outline),
    label: S.current.removeMix,
    run: () async {
      ref.read(instantMixesProvider.notifier).remove(item.id);
      _say(S.current.removedName(item.name));
    },
  );

  ItemAction editCover() => ItemAction(
    entry: ContextMenuEntry.editCover,
    icon: const ItemGlyph(Icons.palette_outlined),
    label: S.current.editCover,
    run: () async {
      if (!_mounted) return;
      await dialogs.editCover!(context, item);
    },
  );

  ItemAction editSmartRules() => ItemAction(
    entry: ContextMenuEntry.editSmartRules,
    icon: const ItemGlyph(Icons.tune),
    label: S.current.editRules,
    run: () async {
      if (!_mounted) return;
      await dialogs.editSmartRules!(context, ref, item);
    },
  );

  ItemAction saveSmartAsPlaylist() => ItemAction(
    entry: ContextMenuEntry.saveSmartAsPlaylist,
    icon: const ItemGlyph(Icons.playlist_add),
    label: S.current.saveAsPlaylist,
    run: () async {
      if (!_mounted) return;
      await dialogs.saveSmartAsPlaylist!(context, ref, item);
    },
  );

  ItemAction deleteSmartPlaylist() => ItemAction(
    entry: ContextMenuEntry.deleteSmartPlaylist,
    icon: const ItemGlyph(Icons.delete_outline),
    label: S.current.deleteSmartPlaylist,
    run: () async {
      if (!_mounted) return;
      await dialogs.deleteSmartPlaylist!(context, ref, item);
    },
  );

  ItemAction playNext() => ItemAction(
    entry: ContextMenuEntry.playNext,
    icon: const ItemGlyph(Icons.playlist_play),
    label: S.current.playNext,
    run: () => _enqueue(playNext: true),
  );

  ItemAction addToQueue() => ItemAction(
    entry: ContextMenuEntry.addToQueue,
    icon: const ItemGlyph(Icons.playlist_add),
    label: S.current.addToQueue,
    run: () => _enqueue(playNext: false),
  );

  Future<void> _enqueue({required bool playNext}) async {
    final List<LibraryItem> songs;
    try {
      songs = await _queueableSongs();
    } on Object {
      _say(S.current.couldNotQueue(item.name));
      return;
    }
    if (songs.isEmpty) {
      _say(S.current.nothingToQueueIn(item.name));
      return;
    }
    final notifier = ref.read(playbackProvider.notifier);
    final set = item.kind == ItemKind.song ? null : item;
    final queued = playNext
        ? await notifier.playNextAll(songs, set: set)
        : await notifier.addAllToQueue(songs, set: set);
    if (!queued) {
      _say(S.current.couldNotQueue(item.name));
    } else if (playNext) {
      _say(S.current.playingNext);
    } else {
      _say(S.current.addedToQueue);
    }
  }

  Future<List<LibraryItem>> _queueableSongs() async {
    final playback = ref.read(setPlaybackProvider.notifier);
    return switch (item.kind) {
      ItemKind.song => [item],
      ItemKind.album => playback.albumSongs(item.id),
      ItemKind.playlist => playback.playlistSongs(item.id),
      _ => const [],
    };
  }

  ItemAction instantMix() => ItemAction(
    entry: ContextMenuEntry.instantMix,
    icon: const ItemSvg(SvgPictures.compassIcon),
    label: switch (item.kind) {
      ItemKind.album => S.current.startAlbumMix,
      ItemKind.artist => S.current.startArtistMix,
      _ => S.current.startSongMix,
    },
    run: () async {
      if (_guardOffline()) return;
      try {
        final mix = await ref.read(instantMixesProvider.notifier).create(item);
        if (mix == null) {
          _say(S.current.noMixAvailableFor(item.name));
          return;
        }
        _navigate(InstantMixDestination(mix.item));
        await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
      } on Object {
        _say(S.current.couldNotStartInstantMixFor(item.name));
      }
    },
  );

  ItemAction genreMix() => ItemAction(
    entry: ContextMenuEntry.genreMix,
    icon: const ItemSvg(SvgPictures.compassIcon),
    label: ref.read(serverCapabilitiesProvider).soundSearch
        ? S.current.startGenreRadio
        : S.current.startGenreMix,
    run: () async {
      if (_guardOffline()) return;
      try {
        final mix = await ref
            .read(instantMixesProvider.notifier)
            .createGenreMix(item);
        if (mix == null) {
          _say(S.current.noSongsFoundFor(item.name));
          return;
        }
        _navigate(InstantMixDestination(mix.item));
        await ref.read(setPlaybackProvider.notifier).playInstantMix(mix);
      } on Object {
        _say(S.current.couldNotStartMixFor(item.name));
      }
    },
  );

  ItemAction download() {
    final item = this.item;
    bool downloaded(T Function<T>(ProviderListenable<T> provider) get) =>
        switch (item.kind) {
          ItemKind.album || ItemKind.playlist =>
            get(downloadBadgeProvider((item.kind, item.id))) != null,
          _ => get(isSongDownloadedProvider(item.id)).valueOrNull ?? false,
        };
    ItemActionLook look(bool downloaded) => (
      icon: ItemGlyph(downloaded ? Icons.delete_outline : JPlayer.download),
      label: downloaded ? S.current.removeDownload : S.current.download,
    );
    return ItemAction.live(
      entry: ContextMenuEntry.download,
      look: look(downloaded(ref.read)),
      liveLook: (ref) => look(downloaded(ref.watch)),
      run: () async {
        final downloading = ref.read(downloadProgressProvider(item.id)) != null;
        final result = await ref
            .read(downloadActionsProvider)
            .toggle(
              item,
              downloading: downloading,
              blockedOffline: _guardOffline,
            );
        if (result == DownloadToggle.removed) {
          _say(S.current.removedFromDownloads(item.name));
        }
      },
    );
  }

  ItemAction like(Future<void> Function(LibraryItem item) onLike) {
    final isFavorite = item.userData.isFavorite;
    return ItemAction(
      entry: ContextMenuEntry.like,
      icon: ItemGlyph(isFavorite ? Icons.favorite : Icons.favorite_border),
      label: isFavorite
          ? S.current.removeFromFavourites
          : S.current.addToFavourites,
      run: () async {
        if (_guardOffline()) return;
        await onLike(item);
      },
    );
  }

  ItemAction pin({required bool isDesktop}) {
    final itemId = item.id;
    ItemActionLook look(bool pinned) => (
      icon: ItemGlyph(pinned ? Icons.push_pin : Icons.push_pin_outlined),
      label: switch ((pinned, isDesktop)) {
        (true, true) => S.current.unpinFromSidebar,
        (true, false) => S.current.unpinFromHome,
        (false, true) => S.current.pinToSidebar,
        (false, false) => S.current.pinToHome,
      },
    );
    return ItemAction.live(
      entry: ContextMenuEntry.pin,
      look: look(ref.read(isPinnedProvider(itemId))),
      liveLook: (ref) => look(ref.watch(isPinnedProvider(itemId))),
      run: () => ref.read(pinsProvider.notifier).toggle(item),
    );
  }

  ItemAction goToArtist() => ItemAction(
    entry: ContextMenuEntry.goToArtist,
    icon: const ItemGlyph(CupertinoIcons.person),
    label: S.current.goToArtist,
    run: () async {
      final artistId = item.effectiveArtists.first.id;
      final target = await ref
          .read(libraryActionsProvider)
          .lookup(artistId, kind: ItemKind.artist);
      _navigate(ArtistDestination(target));
    },
  );

  ItemAction goToAlbum() => ItemAction(
    entry: ContextMenuEntry.goToAlbum,
    icon: const ItemGlyph(Icons.album_outlined),
    label: S.current.goToAlbum,
    run: () async {
      final target = await ref
          .read(libraryActionsProvider)
          .lookup(item.albumId!, kind: ItemKind.album);
      if (!_mounted) return;
      _navigate(AlbumDestination(target));
    },
  );

  ItemAction? metadataLinks() {
    final links = metadataLinksFor(item.externalIds);
    if (links.isEmpty) return null;
    return ItemAction(
      entry: ContextMenuEntry.metadataLinks,
      icon: const ItemGlyph(Icons.link),
      label: S.current.viewOn,
      children: [
        for (final link in links)
          ItemAction(
            entry: ContextMenuEntry.metadataLinks,
            icon: link.icon == null
                ? const ItemGlyph(Icons.open_in_new)
                : ItemSvg(link.icon!),
            label: link.label,
            run: () async {
              final opened = await launchUrl(
                link.uri,
                mode: LaunchMode.externalApplication,
              );
              if (!opened) _say(S.current.couldNotOpen(link.label));
            },
          ),
      ],
    );
  }
}
