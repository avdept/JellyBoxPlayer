import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/domain/models/library_item/audio_source_info.dart';

class DownloadTask {
  DownloadTask({
    required this.id,
    required this.name,
    required this.url,
    required this.destination,
  });

  final String id;
  final String name;
  final String url;
  final String destination;

  final ValueNotifier<DownloadStatus> status = ValueNotifier(
    DownloadStatus.pending,
  );

  final ValueNotifier<double?> progress = ValueNotifier(0);

  AudioSourceInfo? delivered;

  bool rewrapsOpusToCaf = false;

  bool get isDownloadingNow => const {
    DownloadStatus.downloading,
    DownloadStatus.paused,
  }.contains(status.value);

  void dispose() {
    status.dispose();
    progress.dispose();
  }
}
