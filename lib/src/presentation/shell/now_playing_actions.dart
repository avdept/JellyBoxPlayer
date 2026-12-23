import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';

String get needsConnectionMessage => S.current.thisActionNeedsAConnection;

Future<void> likePlayingSong(
  WidgetRef ref,
  LibraryItem song, {
  required void Function(String message) notify,
}) async {
  final saved = await ref.read(barControlsProvider).toggleFavourite(song);
  if (!saved) notify(needsConnectionMessage);
}

Future<void> ratePlayingSong(
  WidgetRef ref,
  LibraryItem song,
  int rating, {
  required void Function(String message) notify,
}) async {
  final saved = await ref.read(barControlsProvider).rate(song, rating);
  if (saved) return;
  notify(needsConnectionMessage);
  throw StateError('Rating not saved');
}

Future<LibraryItem?> playingSongAlbum(WidgetRef ref) async {
  final albumId = ref.read(barSongProvider)?.albumId;
  if (albumId == null) return null;
  return ref.read(libraryActionsProvider).lookup(albumId, kind: ItemKind.album);
}

void playFromSongList(
  WidgetRef ref,
  LibraryItem song,
  List<LibraryItem> songs,
) {
  final album = LibraryItem(
    id: song.albumId ?? song.id,
    name: song.albumName ?? '',
    kind: ItemKind.album,
    albumArtist: song.albumArtist,
    albumArtists: song.albumArtists,
    images: song.images,
  );
  unawaited(ref.read(playbackProvider.notifier).play(song, songs, album));
}
