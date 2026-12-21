import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/image_service_provider.dart';

ImageProvider pinnedItemCover(
  WidgetRef ref,
  PinnedItem pin, {
  required int size,
}) {
  final local = DownloadPaths.coverFile(pin.itemId)?.uri;
  return ref
      .read(imageServiceProvider)
      .artworkImage(local ?? pin.imageUrl, size: size);
}

String pinnedItemKindLabel(ItemKind kind) => switch (kind) {
  ItemKind.song => S.current.song,
  ItemKind.album => S.current.album,
  ItemKind.artist => S.current.artist,
  ItemKind.playlist => S.current.playlist,
  _ => '',
};

Future<LibraryItem?> resolvePinnedItem(
  WidgetRef ref,
  PinnedItem pin, {
  void Function(String message)? notify,
}) async {
  notify ??= (_) {};
  if (ref.read(isOfflineProvider)) {
    notify(S.current.notAvailableOffline);
    return null;
  }
  try {
    return await ref
        .read(libraryActionsProvider)
        .lookup(pin.itemId, kind: pin.kind);
  } on Object {
    notify(S.current.couldNotOpenQuoted(pin.name));
    return null;
  }
}

Future<void> playResolvedPinnedItem(
  WidgetRef ref,
  LibraryItem item, {
  void Function(String message)? notify,
}) async {
  final notifier = ref.read(setPlaybackProvider.notifier);
  try {
    final result = await switch (item.kind) {
      ItemKind.album => notifier.playAlbum(item),
      ItemKind.artist => notifier.playArtist(item),
      ItemKind.playlist => notifier.playPlaylist(item),
      ItemKind.song => notifier.playSongs(item, [item]),
      _ => Future.value(SetPlaybackResult.busy),
    };
    if (result == SetPlaybackResult.empty) {
      notify?.call(S.current.nothingToPlayIn(item.name));
    }
  } on Object {
    notify?.call(S.current.couldNotStartPlaying(item.name));
  }
}
