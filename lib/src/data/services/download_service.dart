import 'dart:async';
import 'dart:io';

import 'package:background_downloader/background_downloader.dart' as bd;
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/audio/opus_caf.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/services/album_cover_store.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:logging/logging.dart';
import 'package:path/path.dart' as p;

const _secretQueryKeys = {'ApiKey', 'api_key', 'X-Emby-Token', 't', 's', 'p'};

class DownloadService {
  DownloadService() {
    _forwardDownloaderLogs();
  }

  static var _forwardingLogs = false;

  static void _forwardDownloaderLogs() {
    if (_forwardingLogs || !kDebugMode) return;
    _forwardingLogs = true;
    hierarchicalLoggingEnabled = true;
    for (final name in const ['FileDownloader', 'DesktopDownloader']) {
      Logger(name)
        ..level = Level.ALL
        ..onRecord.listen(
          (record) => debugPrint('[Download] ${record.message}'),
        );
    }
  }

  static String _redacted(String url) {
    final uri = Uri.parse(url);
    return uri
        .replace(
          queryParameters: {
            for (final MapEntry(:key, :value) in uri.queryParameters.entries)
              key: _secretQueryKeys.contains(key) ? '***' : value,
          },
        )
        .toString();
  }

  final _covers = AlbumCoverStore();
  final _tasks = <String, DownloadTask>{};
  final _bdTasks = <String, bd.DownloadTask>{};

  Future<String> getDownloadDirectory() => DownloadPaths.init();

  Future<DownloadTask> downloadSong(
    LibraryItem song,
    MediaServerClient client, {
    required String deviceId,
    StreamPreference preference = StreamPreference.original,
  }) async {
    await getDownloadDirectory();
    final albumId = song.albumId;
    final albumSubdir = DownloadPaths.segment(
      albumId == null || albumId.isEmpty ? 'unknown' : albumId,
    );

    // Download through the same transcoding endpoint the player streams from,
    // so codecs the local player can't decode (e.g. ALAC on Android/ExoPlayer)
    // are fetched as a playable, still-lossless FLAC rather than the raw
    // original. The file extension must match the container that endpoint
    // actually returns. See [AudioStreamProfile].
    final target = StreamTargetProfile.download().withPreference(preference);
    final resolved = await client.resolveStreamSource(
      song,
      playSessionId: 'download-$deviceId-${song.id}',
      target: target,
    );

    final fileName = DownloadPaths.fileName(song.id, resolved.outputContainer);
    final destination = DownloadPaths.songPath(albumSubdir, fileName)!;
    final albumDirectory = Directory(destination).parent;
    await albumDirectory.create(recursive: true);
    if (!await DownloadPaths.isResolvedWithinRoot(albumDirectory.path)) {
      throw UnsafePathException(destination, DownloadPaths.root!);
    }

    final task = DownloadTask(
      id: song.id,
      name: song.name,
      url: resolved.uri.toString(),
      destination: destination,
    );
    if (resolved.requiresTranscode) task.delivered = resolved.delivered;
    task.rewrapsOpusToCaf =
        target.rewrapsOpusToCaf &&
        isOggOpus(
          container: resolved.outputContainer,
          codec: resolved.delivered?.codec,
        );

    _tasks[song.id] = task;
    unawaited(_startDownload(task, albumSubdir, fileName));

    return task;
  }

  Future<void> _startDownload(
    DownloadTask task,
    String albumSubdir,
    String fileName,
  ) async {
    task.status.value = DownloadStatus.downloading;

    final custom = DownloadPaths.customRoot;
    final bdTask = bd.DownloadTask(
      taskId: task.id,
      url: task.url,
      filename: fileName,
      directory: custom
          ? p.dirname(task.destination).replaceFirst(RegExp('^/+'), '')
          : 'music/$albumSubdir',
      baseDirectory: custom
          ? bd.BaseDirectory.root
          : bd.BaseDirectory.applicationDocuments,
      allowPause: true,
      retries: 3,
    );

    _bdTasks[task.id] = bdTask;

    debugPrint(
      '[Download] Starting "${task.name}" → $fileName from ${_redacted(task.url)}',
    );

    final result = await bd.FileDownloader().download(
      bdTask,
      onProgress: (progress) {
        task.progress.value = progress;
        debugPrint(
          '[Download] "${task.name}": ${(progress * 100).toStringAsFixed(1)}%',
        );
      },
      onStatus: (status) {
        debugPrint('[Download] "${task.name}" status: $status');
        switch (status) {
          case bd.TaskStatus.running:
            task.status.value = DownloadStatus.downloading;
          case bd.TaskStatus.paused:
            task.status.value = DownloadStatus.paused;
          case bd.TaskStatus.failed:
          case bd.TaskStatus.notFound:
            task.status.value = DownloadStatus.failed;
          case bd.TaskStatus.canceled:
            task.status.value = DownloadStatus.canceled;
          case bd.TaskStatus.complete:
            task.progress.value = 1;
            task.status.value = DownloadStatus.completed;
          default:
            break;
        }
      },
    );

    debugPrint(
      '[Download] "${task.name}" finished with result: ${result.status} (exception: ${result.exception})',
    );

    // Ensure final state is set after await returns
    if (result.status == bd.TaskStatus.complete) {
      task.progress.value = 1;
      task.status.value = DownloadStatus.completed;
    } else if (result.status == bd.TaskStatus.failed ||
        result.status == bd.TaskStatus.notFound) {
      task.status.value = DownloadStatus.failed;
    }
  }

  Future<File?> downloadAlbumCover(String albumId, Uri? uri) =>
      _covers.ensure(albumId, uri);

  Future<void> pauseDownload(String id) async {
    final bdTask = _bdTasks[id];
    if (bdTask != null) {
      await bd.FileDownloader().pause(bdTask);
    }
  }

  Future<void> resumeDownload(String id) async {
    final bdTask = _bdTasks[id];
    if (bdTask != null) {
      await bd.FileDownloader().resume(bdTask);
    }
  }

  Future<void> cancelAll() async {
    for (final id in [..._tasks.keys]) {
      await cancelDownload(id);
    }
  }

  Future<void> cancelDownload(String id) async {
    final task = _tasks[id];
    if (task != null) {
      final bdTask = _bdTasks.remove(id);
      if (bdTask != null) {
        await bd.FileDownloader().cancelTasksWithIds([id]);
      }
      task.status.value = DownloadStatus.canceled;
      File(task.destination).delete().ignore();
      _tasks.remove(id);
    }
  }
}
