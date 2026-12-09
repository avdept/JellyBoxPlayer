import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/core/downloads/storage_volumes.dart';
import 'package:jplayer/src/core/enums/download_status.dart';
import 'package:jplayer/src/data/providers/download_database_provider.dart';
import 'package:jplayer/src/data/storages/download_database.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/download_activity_provider.dart';
import 'package:jplayer/src/domain/providers/downloads_revision_provider.dart';

enum LocationChange { switched, hasDownloads, downloading }

class DownloadLocationSwitcher {
  DownloadLocationSwitcher({
    required DownloadDatabase database,
    required bool Function() downloading,
    required void Function(String location) save,
    Future<String> Function()? defaultRoot,
  }) : _database = database,
       _downloading = downloading,
       _save = save,
       _defaultRoot = defaultRoot ?? DownloadPaths.defaultRoot;

  final DownloadDatabase _database;
  final bool Function() _downloading;
  final void Function(String location) _save;
  final Future<String> Function() _defaultRoot;

  Future<LocationChange> switchTo(String location) async {
    if (_downloading()) return LocationChange.downloading;
    if (await _database.hasDownloadsOnAnyServer()) {
      return LocationChange.hasDownloads;
    }
    final root = DownloadPaths.rootFor(location) ?? await _defaultRoot();
    try {
      await Directory(root).create(recursive: true);
    } on FileSystemException catch (error) {
      debugPrint('[Downloads] cannot create $root: $error');
    }
    DownloadPaths.useRoot(root, custom: location.isNotEmpty);
    _save(location);
    return LocationChange.switched;
  }
}

final storageVolumesProvider = Provider<StorageVolumes>(
  (ref) => const StorageVolumes(),
);

final AutoDisposeFutureProvider<List<StorageVolume>> removableVolumesProvider =
    FutureProvider.autoDispose<List<StorageVolume>>(
      (ref) => ref.watch(storageVolumesProvider).removable(),
    );

const Set<DownloadStatus> _settled = {
  DownloadStatus.completed,
  DownloadStatus.failed,
  DownloadStatus.canceled,
};

final Provider<DownloadLocationSwitcher> downloadLocationSwitcherProvider =
    Provider<DownloadLocationSwitcher>(
      (ref) => DownloadLocationSwitcher(
        database: ref.watch(downloadDatabaseProvider),
        downloading: () {
          final activity = ref.read(downloadActivityProvider);
          return activity.collections.isNotEmpty ||
              activity.songs.values.any(
                (task) => !_settled.contains(task.status.value),
              );
        },
        save: (location) {
          ref
              .read(appSettingsProvider.notifier)
              .setValue(AppSetting.downloadLocation, location);
          ref.read(downloadsRevisionProvider.notifier).bump();
        },
      ),
    );
