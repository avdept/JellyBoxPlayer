import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UnsafePathException implements Exception {
  const UnsafePathException(this.path, this.root);

  final String path;
  final String root;

  @override
  String toString() => 'UnsafePathException: $path escapes $root';
}

class DownloadPaths {
  DownloadPaths._();

  static const coverFileName = 'cover.jpg';
  static const musicDirectoryName = 'music';

  static final _safeSegment = RegExp(r'^[A-Za-z0-9_-]{1,128}$');
  static final _safeExtension = RegExp(r'^[a-z0-9]{1,8}$');
  static final _reservedNames = RegExp(
    r'^(con|prn|aux|nul|com[0-9]|lpt[0-9])$',
    caseSensitive: false,
  );

  static String? _root;

  static String? get root => _root;

  @visibleForTesting
  static set root(String? path) {
    _root = path;
    _customRoot = false;
  }

  static Future<String> init() async {
    final existing = _root;
    if (existing != null) return existing;

    final custom = rootFor(await _storedLocation());
    final root = custom ?? await defaultRoot();
    try {
      final musicDir = Directory(root);
      if (!musicDir.existsSync()) await musicDir.create(recursive: true);
    } on FileSystemException catch (e) {
      debugPrint('DownloadPaths: $root unavailable: $e');
    }
    final raced = _root;
    if (raced != null) return raced;
    _customRoot = custom != null;
    return _root = root;
  }

  static Future<String> defaultRoot() async =>
      p.join(await _documentsDirectory(), musicDirectoryName);

  static String? rootFor(String location) =>
      location.isEmpty ? null : p.join(location, musicDirectoryName);

  static bool _customRoot = false;

  static bool get customRoot => _customRoot;

  static void useRoot(String root, {required bool custom}) {
    _customRoot = custom;
    _root = root;
  }

  static Future<String> _storedLocation() async {
    if (!Platform.isAndroid) return '';
    try {
      return AppSettingsNotifier.valueIn(
        await SharedPreferences.getInstance(),
        AppSetting.downloadLocation,
      );
    } on Object catch (e) {
      debugPrint('DownloadPaths: stored location unreadable: $e');
      return '';
    }
  }

  static Future<String> _documentsDirectory() async {
    try {
      return (await getApplicationDocumentsDirectory()).path;
    } on MissingPlatformDirectoryException catch (e) {
      final environment = Platform.environment;
      final fallback = documentsFallback(
        environment: environment,
        userDirs: _readUserDirs(environment),
      );
      debugPrint('DownloadPaths: $e, falling back to $fallback');
      return fallback ?? (await getApplicationSupportDirectory()).path;
    }
  }

  static String? _readUserDirs(Map<String, String> environment) {
    final config = environment['XDG_CONFIG_HOME'];
    final home = environment['HOME'];
    final base = (config != null && config.isNotEmpty)
        ? config
        : (home != null && home.isNotEmpty)
        ? p.join(home, '.config')
        : null;
    if (base == null) return null;
    try {
      final file = File(p.join(base, 'user-dirs.dirs'));
      return file.existsSync() ? file.readAsStringSync() : null;
    } on FileSystemException {
      return null;
    }
  }

  @visibleForTesting
  static String? documentsFallback({
    required Map<String, String> environment,
    String? userDirs,
  }) {
    final fromEnv = environment['XDG_DOCUMENTS_DIR'];
    if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;

    final home = environment['HOME'];
    final hasHome = home != null && home.isNotEmpty;

    if (userDirs != null) {
      final line = RegExp(
        r'^\s*XDG_DOCUMENTS_DIR\s*=\s*"([^"]*)"\s*$',
        multiLine: true,
      ).firstMatch(userDirs);
      final value = line?.group(1);
      if (value != null) {
        if (value.startsWith(r'$HOME')) {
          if (hasHome) {
            final rest = value.substring(5).replaceFirst(RegExp('^/+'), '');
            if (rest.isNotEmpty) return p.join(home, rest);
          }
        } else if (p.isAbsolute(value)) {
          return value;
        }
      }
    }

    return hasHome ? p.join(home, 'Documents') : null;
  }

  static String segment(String id) {
    if (id.isEmpty) {
      throw ArgumentError.value(id, 'id', 'must not be empty');
    }
    if (_safeSegment.hasMatch(id) && !_reservedNames.hasMatch(id)) return id;
    return sha256.convert(utf8.encode(id)).toString();
  }

  static String fileName(String id, String extension) {
    final normalized = extension.toLowerCase();
    if (!_safeExtension.hasMatch(normalized)) {
      throw ArgumentError.value(extension, 'extension', 'unsafe extension');
    }
    return '${segment(id)}.$normalized';
  }

  static String resolveWithin(String root, List<String> segments) {
    final path = p.normalize(p.joinAll([root, ...segments]));
    if (!p.isWithin(root, path)) throw UnsafePathException(path, root);
    return path;
  }

  static Future<bool> isResolvedWithinRoot(String path) async {
    final root = _root;
    if (root == null) return false;
    try {
      final realRoot = await Directory(root).resolveSymbolicLinks();
      final realPath = await Directory(path).resolveSymbolicLinks();
      return p.isWithin(realRoot, realPath);
    } on FileSystemException {
      return false;
    }
  }

  static String? albumDirectory(String albumId) {
    final root = _root;
    if (root == null) return null;
    if (albumId.isEmpty) {
      debugPrint('[Downloads] refusing empty album id');
      return null;
    }
    return resolveWithin(root, [segment(albumId)]);
  }

  static String? coverPath(String albumId) {
    final root = _root;
    if (root == null || albumId.isEmpty) return albumDirectory(albumId);
    return resolveWithin(root, [segment(albumId), coverFileName]);
  }

  static String? songPath(String albumId, String fileName) {
    final root = _root;
    if (root == null) return null;
    if (fileName.isEmpty || p.basename(fileName) != fileName) {
      throw ArgumentError.value(fileName, 'fileName', 'must be a bare name');
    }
    return resolveWithin(root, [segment(albumId), fileName]);
  }

  static File? coverFile(String? albumId) {
    if (albumId == null || albumId.isEmpty) return null;
    final path = coverPath(albumId);
    if (path == null) return null;
    final file = File(path);
    return file.existsSync() ? file : null;
  }

  static Future<void> deleteAlbumDirectory(String albumId) async {
    final path = albumDirectory(albumId);
    if (path == null) return;
    final directory = Directory(path);
    if (!directory.existsSync()) return;
    if (!await isResolvedWithinRoot(path)) {
      debugPrint('[Downloads] refusing to delete $path outside $_root');
      return;
    }
    await directory.delete(recursive: true);
  }
}

class StoredFilePath {
  StoredFilePath._();

  static bool isAbsolute(String path) =>
      p.posix.isAbsolute(path) || p.windows.isAbsolute(path);

  static String relativeTo(String path, {required String? root}) {
    if (root == null || !p.isWithin(root, path)) return path;
    return p.split(p.relative(path, from: root)).join('/');
  }

  static String? relativize(String path, {required int depth}) {
    if (!isAbsolute(path)) return null;
    final segments = _segments(path);
    if (segments.length <= depth) return null;
    final tail = segments.sublist(segments.length - depth);
    if (tail.any((segment) => segment == '.' || segment == '..')) return null;
    return tail.join('/');
  }

  static String? resolve(
    String stored, {
    required String? root,
    required int depth,
  }) {
    if (root == null) return isAbsolute(stored) ? stored : null;
    final relative = isAbsolute(stored)
        ? relativize(stored, depth: depth)
        : stored;
    if (relative == null) return null;
    final segments = [
      for (final segment in relative.split('/'))
        if (segment.isNotEmpty) segment,
    ];
    if (segments.isEmpty) return null;
    try {
      return DownloadPaths.resolveWithin(root, segments);
    } on UnsafePathException {
      return null;
    }
  }

  static List<String> _segments(String path) {
    final parts = path.contains('/') ? path.split('/') : path.split(r'\');
    return [
      for (final part in parts)
        if (part.isNotEmpty) part,
    ];
  }
}
