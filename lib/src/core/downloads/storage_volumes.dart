import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
class StorageVolume {
  const StorageVolume({
    required this.path,
    required this.freeBytes,
    required this.totalBytes,
    this.label,
  });

  final String path;
  final String? label;
  final int freeBytes;
  final int totalBytes;
}

class StorageVolumes {
  const StorageVolumes();

  static const _channel = MethodChannel('jellybox/platform');

  Future<List<StorageVolume>> removable() async {
    if (!Platform.isAndroid) return const [];
    try {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'removableVolumes',
      );
      return [
        for (final volume in raw ?? const <Map<Object?, Object?>>[])
          if (volume case {
            'path': final String path,
            'freeBytes': final int freeBytes,
            'totalBytes': final int totalBytes,
          })
            StorageVolume(
              path: path,
              label: volume['label'] as String?,
              freeBytes: freeBytes,
              totalBytes: totalBytes,
            ),
      ];
    } on PlatformException catch (error) {
      debugPrint('[Storage] volumes unavailable: $error');
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }
}
