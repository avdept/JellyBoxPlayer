import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';

String get queueNeedsConnectionMessage => S.current.thisActionNeedsAConnection;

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

  void moveQueued(int from, int to) => ref
      .read(playbackProvider.notifier)
      .moveInQueue(from, to > from ? to - 1 : to);

  Future<void> toggleQueuedFavourite(LibraryItem song) async {
    final saved = await ref.read(barControlsProvider).toggleFavourite(song);
    if (!saved) notify(queueNeedsConnectionMessage);
  }

  Future<void> rateQueued(LibraryItem song, int rating) async {
    final saved = await ref.read(barControlsProvider).rate(song, rating);
    if (saved) return;
    notify(queueNeedsConnectionMessage);
    throw StateError('Rating not saved');
  }
}
