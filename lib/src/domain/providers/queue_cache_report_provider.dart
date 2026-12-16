import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/queue_cache_database.dart';
import 'package:jplayer/src/domain/providers/forward_cache_provider.dart';

export 'package:jplayer/src/data/storages/queue_cache_database.dart'
    show CacheDetail;

final AutoDisposeFutureProvider<List<CacheDetail>> queueCacheReportProvider =
    FutureProvider.autoDispose<List<CacheDetail>>((ref) {
      ref.watch(forwardCacheProvider);
      return ref.watch(queueCacheDatabaseProvider).detailedEntries();
    });

class QueueCacheActions {
  const QueueCacheActions(this._ref);

  final Ref _ref;

  Future<void> purge() async {
    await _ref.read(queueCacheServiceProvider).purge();
    _ref.invalidate(queueCacheReportProvider);
  }
}

final queueCacheActionsProvider = Provider<QueueCacheActions>(
  QueueCacheActions.new,
);
