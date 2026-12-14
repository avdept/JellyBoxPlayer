import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/companion/companion_client.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';
import 'package:jplayer/src/core/telemetry/telemetry.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';

enum UploadBatchStatus { uploading, starting, started, failed, cancelled }

@immutable
class UploadBatch {
  const UploadBatch({
    required this.id,
    required this.title,
    required this.fileCount,
    required this.totalBytes,
    this.sentBytes = 0,
    this.status = UploadBatchStatus.uploading,
    this.error,
    this.jobId,
  });

  final int id;
  final String title;
  final int fileCount;
  final int totalBytes;
  final int sentBytes;
  final UploadBatchStatus status;
  final String? error;
  final String? jobId;

  double get progress => totalBytes == 0 ? 0 : sentBytes / totalBytes;

  UploadBatch copyWith({
    int? sentBytes,
    UploadBatchStatus? status,
    String? error,
    String? jobId,
  }) => UploadBatch(
    id: id,
    title: title,
    fileCount: fileCount,
    totalBytes: totalBytes,
    sentBytes: sentBytes ?? this.sentBytes,
    status: status ?? this.status,
    error: error ?? this.error,
    jobId: jobId ?? this.jobId,
  );
}

@immutable
class CompanionImportState {
  const CompanionImportState({
    this.batches = const [],
    this.jobs = const {},
    this.albumErrors = const {},
    this.busyAlbums = const {},
  });

  final List<UploadBatch> batches;
  final Map<String, CompanionJob> jobs;
  final Map<String, String> albumErrors;
  final Set<String> busyAlbums;

  bool get isEmpty => batches.isEmpty && jobs.isEmpty;

  bool get active =>
      batches.any(
        (b) =>
            b.status == UploadBatchStatus.uploading ||
            b.status == UploadBatchStatus.starting,
      ) ||
      jobs.values.any((j) => !j.finished);

  CompanionJob? jobFor(UploadBatch batch) =>
      batch.jobId == null ? null : jobs[batch.jobId];

  CompanionImportState copyWith({
    List<UploadBatch>? batches,
    Map<String, CompanionJob>? jobs,
    Map<String, String>? albumErrors,
    Set<String>? busyAlbums,
  }) => CompanionImportState(
    batches: batches ?? this.batches,
    jobs: jobs ?? this.jobs,
    albumErrors: albumErrors ?? this.albumErrors,
    busyAlbums: busyAlbums ?? this.busyAlbums,
  );
}

String albumKey(String jobId, int index) => '$jobId/$index';

class CompanionImportNotifier extends StateNotifier<CompanionImportState> {
  CompanionImportNotifier(
    Ref ref, {
    this.reconnectDelay = const Duration(seconds: 3),
  }) : _ref = ref,
       super(const CompanionImportState()) {
    _ref.listen(companionPairedProvider, (_, paired) {
      if (!paired) _reset();
    });
  }

  final Ref _ref;
  final Duration reconnectDelay;
  final _cancels = <int, CancelToken>{};
  var _nextBatch = 0;
  StreamSubscription<CompanionEvent>? _events;
  Timer? _reconnect;

  CompanionClient get _client => _ref.read(companionProvider.notifier).client();

  Future<void> send(List<UploadItem> items, {required String title}) async {
    if (items.isEmpty || !_ref.read(companionPairedProvider)) return;
    Telemetry.track('companion-imported');
    final id = _nextBatch++;
    final total = items.fold<int>(0, (n, i) => n + i.length);
    final cancel = _cancels[id] = CancelToken();
    _setBatch(
      UploadBatch(
        id: id,
        title: title,
        fileCount: items.length,
        totalBytes: total,
      ),
    );
    final client = _client;
    final uploadIds = <String>[];
    var done = 0;
    try {
      for (final item in items) {
        final base = done;
        uploadIds.add(
          await client.upload(
            item,
            cancel: cancel,
            onProgress: (sent) => _updateBatch(
              id,
              (b) => b.copyWith(sentBytes: base + sent),
            ),
          ),
        );
        done += item.length;
      }
      _updateBatch(
        id,
        (b) => b.copyWith(sentBytes: total, status: UploadBatchStatus.starting),
      );
      final job = await client.createJob(uploadIds);
      if (!mounted) return;
      state = state.copyWith(jobs: {...state.jobs, job.id: job});
      _updateBatch(
        id,
        (b) => b.copyWith(status: UploadBatchStatus.started, jobId: job.id),
      );
      _listen();
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) {
        _updateBatch(
          id,
          (b) => b.copyWith(status: UploadBatchStatus.cancelled),
        );
      } else {
        _fail(id, CompanionException.from(error));
      }
    } on CompanionException catch (error) {
      _fail(id, error);
    } finally {
      _cancels.remove(id);
    }
  }

  void cancel(int batchId) => _cancels[batchId]?.cancel();

  void clearFinished() {
    bool finished(UploadBatch b) => switch (b.status) {
      UploadBatchStatus.failed || UploadBatchStatus.cancelled => true,
      UploadBatchStatus.started => state.jobFor(b)?.finished ?? true,
      _ => false,
    };
    final gone = state.batches.where(finished).toList();
    if (gone.isEmpty) return;
    final jobs = {...state.jobs};
    for (final b in gone) {
      jobs.remove(b.jobId);
    }
    state = state.copyWith(
      batches: [
        for (final b in state.batches)
          if (!finished(b)) b,
      ],
      jobs: jobs,
    );
  }

  Future<void> dismiss(UploadBatch batch) async {
    cancel(batch.id);
    final job = state.jobFor(batch);
    if (job != null && job.state != CompanionJobState.done) {
      try {
        await _client.deleteJob(job.id);
      } on CompanionException catch (error) {
        if (!mounted) return;
        if (error.unauthorized) {
          await _ref.read(companionProvider.notifier).deviceRemoved();
          return;
        }
        if (error.status != 404) {
          _updateBatch(batch.id, (b) => b.copyWith(error: error.message));
          return;
        }
      }
      if (!mounted) return;
    }
    final jobs = {...state.jobs}..remove(batch.jobId);
    state = state.copyWith(
      batches: [
        for (final b in state.batches)
          if (b.id != batch.id) b,
      ],
      jobs: jobs,
    );
    if (!state.active) _stopListening();
  }

  Future<void> add(String jobId, CompanionAlbum album, {String? duplicate}) =>
      _albumAction(
        jobId,
        album,
        () => _client.addAlbum(jobId, album.index, duplicate: duplicate),
      );

  Future<void> skip(String jobId, CompanionAlbum album) => _albumAction(
    jobId,
    album,
    () => _client.skipAlbum(jobId, album.index),
  );

  Future<void> _albumAction(
    String jobId,
    CompanionAlbum album,
    Future<CompanionJob> Function() action,
  ) async {
    final key = albumKey(jobId, album.index);
    state = state.copyWith(
      busyAlbums: {...state.busyAlbums, key},
      albumErrors: {...state.albumErrors}..remove(key),
    );
    try {
      final job = await action();
      if (!mounted) return;
      _upsert(job);
    } on CompanionException catch (error) {
      if (!mounted) return;
      if (error.unauthorized) {
        await _ref.read(companionProvider.notifier).deviceRemoved();
        return;
      }
      state = state.copyWith(
        albumErrors: {...state.albumErrors, key: error.message},
      );
    } finally {
      if (mounted) {
        state = state.copyWith(busyAlbums: {...state.busyAlbums}..remove(key));
      }
    }
  }

  void _listen() {
    if (_events != null) return;
    _reconnect?.cancel();
    final client = _client;
    _events = client.events().listen(
      (event) => switch (event) {
        JobChanged(:final job) => _upsert(job),
        JobDeleted(:final id) => _removeJob(id),
      },
      onError: (Object error) {
        _events = null;
        if (error is CompanionException && error.unauthorized) {
          unawaited(_ref.read(companionProvider.notifier).deviceRemoved());
          return;
        }
        _scheduleReconnect();
      },
      onDone: () {
        _events = null;
        _scheduleReconnect();
      },
      cancelOnError: true,
    );
    unawaited(_catchUp(client));
  }

  Future<void> _catchUp(CompanionClient client) async {
    try {
      final jobs = await client.jobs();
      if (!mounted) return;
      for (final job in jobs) {
        if (state.jobs.containsKey(job.id)) _upsert(job);
      }
    } on CompanionException catch (error) {
      debugPrint('[Companion] job refresh failed: $error');
    }
  }

  void _scheduleReconnect() {
    if (!mounted || !state.active) return;
    _reconnect?.cancel();
    _reconnect = Timer(reconnectDelay, () {
      if (mounted && state.active) _listen();
    });
  }

  void _stopListening() {
    _reconnect?.cancel();
    unawaited(_events?.cancel());
    _events = null;
  }

  void _upsert(CompanionJob job) {
    final known = state.jobs[job.id];
    if (known == null || job.updatedAt.isBefore(known.updatedAt)) return;
    state = state.copyWith(jobs: {...state.jobs, job.id: job});
  }

  void _removeJob(String id) {
    if (!state.jobs.containsKey(id)) return;
    state = state.copyWith(
      jobs: {...state.jobs}..remove(id),
      batches: [
        for (final b in state.batches)
          if (b.jobId != id) b,
      ],
    );
  }

  void _setBatch(UploadBatch batch) {
    state = state.copyWith(batches: [batch, ...state.batches]);
  }

  void _updateBatch(int id, UploadBatch Function(UploadBatch) update) {
    if (!mounted) return;
    state = state.copyWith(
      batches: [
        for (final b in state.batches)
          if (b.id == id) update(b) else b,
      ],
    );
  }

  void _fail(int id, CompanionException error) {
    if (error.unauthorized) {
      unawaited(_ref.read(companionProvider.notifier).deviceRemoved());
    }
    _updateBatch(
      id,
      (b) => b.copyWith(status: UploadBatchStatus.failed, error: error.message),
    );
  }

  void _reset() {
    for (final c in _cancels.values) {
      c.cancel();
    }
    _stopListening();
    if (mounted) state = const CompanionImportState();
  }

  @override
  void dispose() {
    _stopListening();
    for (final c in _cancels.values) {
      c.cancel();
    }
    super.dispose();
  }
}

final companionImportProvider =
    StateNotifierProvider<CompanionImportNotifier, CompanionImportState>(
      CompanionImportNotifier.new,
    );

@immutable
class PendingDrop {
  const PendingDrop({required this.paths, this.bookmarks = const []});

  final List<String> paths;
  final List<Uint8List> bookmarks;
}

final pendingCompanionDropProvider = StateProvider<PendingDrop?>((ref) => null);

final companionPairDialogOpenProvider = StateProvider<bool>((ref) => false);
