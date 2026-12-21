import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';

mixin GenreData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  LibraryItem get genre;

  void notify(String message);

  bool get isPlayLoading => ref.watch(setPlaybackProvider) == genre.id;

  Future<void> loadMoreAlbums() =>
      ref.read(genreAlbumsProvider(genre.id).notifier).loadMore();

  Future<void> onAlbumLikePressed(LibraryItem album) async {
    final updated = await toggleFavourite(ref, album);
    ref.read(genreAlbumsProvider(genre.id).notifier).updateItem(updated);
  }

  Future<void> onPlayPressed() async {
    final name = genre.name;
    try {
      final result = await ref
          .read(setPlaybackProvider.notifier)
          .playGenre(genre);
      if (result == SetPlaybackResult.empty) {
        notify(S.current.nothingToPlayIn(name));
      }
    } on Object catch (_) {
      notify(S.current.couldNotStartPlaying(name));
    }
  }
}
