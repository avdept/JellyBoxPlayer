import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/storages/playback_storage.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/resume_points_provider.dart';
import 'package:jplayer/src/providers/current_account_user_id_provider.dart';
import 'package:jplayer/src/providers/current_server_id_provider.dart';

export 'package:jplayer/src/data/storages/playback_storage.dart'
    show PlaybackSnapshot;

final AutoDisposeFutureProvider<List<ResumePoint>> allResumePointsProvider =
    FutureProvider.autoDispose<List<ResumePoint>>(
      (ref) {
        ref.watch(resumePointsChangedProvider);
        return ref.watch(resumePointDatabaseProvider).all();
      },
    );

final AutoDisposeFutureProvider<PlaybackSnapshot?> savedQueueSnapshotProvider =
    FutureProvider.autoDispose<PlaybackSnapshot?>((ref) {
      final serverId = ref.watch(currentServerIdProvider);
      final userId = ref.watch(currentAccountUserIdProvider);
      if (serverId == null || serverId.isEmpty) return Future.value();
      if (userId == null || userId.isEmpty) return Future.value();
      return PlaybackStorage().load(serverId, userId, adoptLegacy: false);
    });

class DevQueuesActions {
  const DevQueuesActions(this._ref);

  final Ref _ref;

  Future<void> deleteResumePoint(String itemId) async {
    await _ref.read(resumePointDatabaseProvider).delete(itemId);
    _ref.read(resumePointsChangedProvider.notifier).state++;
  }
}

final devQueuesActionsProvider = Provider<DevQueuesActions>(
  DevQueuesActions.new,
);
