import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/presentation/shell/now_playing_actions.dart';

List<String> queueEntryIds(List<LibraryItem> songs) {
  final seen = <String, int>{};
  int occurrence(String id) =>
      seen.update(id, (count) => count + 1, ifAbsent: () => 0);
  return [for (final song in songs) '${song.id}#${occurrence(song.id)}'];
}

mixin QueueData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  void notify(String message);

  List<LibraryItem> get queueSongs => ref.watch(barQueueProvider);

  int? get queueIndex => ref.watch(barQueueIndexProvider);

  int? get infiniteStart =>
      infinitePlayStart(queueSongs, ref.watch(infinitePlayProvider));

  ({int position, int? infiniteStart}) get queuePosition => (
    position: ref.read(barQueueIndexProvider) ?? 0,
    infiniteStart: infinitePlayStart(
      ref.read(barQueueProvider),
      ref.read(infinitePlayProvider),
    ),
  );

  void skipToQueued(int index) => ref.read(barControlsProvider).skipTo(index);

  Future<void> removeQueued(int index) =>
      ref.read(playbackProvider.notifier).removeFromQueue(index);

  Future<void> reorderQueued(int from, int to) =>
      ref.read(playbackProvider.notifier).moveInQueue(from, to);

  void moveQueued(int from, int to) => ref
      .read(playbackProvider.notifier)
      .moveInQueue(from, to > from ? to - 1 : to);

  Future<void> toggleQueuedFavourite(LibraryItem song) =>
      likePlayingSong(ref, song, notify: notify);

  Future<void> rateQueued(LibraryItem song, int rating) =>
      ratePlayingSong(ref, song, rating, notify: notify);
}
