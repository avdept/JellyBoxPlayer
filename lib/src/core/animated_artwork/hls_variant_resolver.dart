import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/animated_artwork/hls_variant.dart';

class HlsVariantResolver {
  HlsVariantResolver({Dio? dio, bool? playSingleFile})
    : _playSingleFile =
          playSingleFile ?? (Platform.isLinux || Platform.isWindows),
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: _timeout,
              receiveTimeout: _timeout,
              sendTimeout: _timeout,
              responseType: ResponseType.plain,
            ),
          );

  static const _timeout = Duration(seconds: 10);
  static const _cacheLimit = 64;

  final Dio _dio;
  final bool _playSingleFile;
  final _resolved = <String, Uri>{};

  Future<Uri> resolve(Uri url, {required int targetWidth}) async {
    if (!_looksLikePlaylist(url)) return url;
    final key = '$url\n$targetWidth';
    final cached = _resolved[key];
    if (cached != null) return cached;

    try {
      final body = await _fetch(url);
      if (body == null) return url;
      final variant = pickHlsVariant(
        parseHlsVariants(body, base: url),
        targetWidth: targetWidth,
      );
      var resolved = variant?.url ?? url;
      if (_playSingleFile) {
        resolved = await _singleFile(variant == null ? body : null, resolved);
      }
      if (resolved == url) return url;
      if (_resolved.length >= _cacheLimit) _resolved.clear();
      return _resolved[key] = resolved;
    } on Object catch (error) {
      debugPrint('[AnimatedCover] variant lookup failed for $url: $error');
      return url;
    }
  }

  Future<Uri> _singleFile(String? body, Uri playlist) async {
    try {
      final media = body ?? await _fetch(playlist);
      if (media == null) return playlist;
      return hlsSingleFile(media, base: playlist) ?? playlist;
    } on Object catch (error) {
      debugPrint('[AnimatedCover] media playlist failed for $playlist: $error');
      return playlist;
    }
  }

  Future<String?> _fetch(Uri url) async {
    final body = (await _dio.getUri<String>(url)).data;
    return body == null || body.isEmpty ? null : body;
  }

  static bool _looksLikePlaylist(Uri url) =>
      url.path.toLowerCase().endsWith('.m3u8');
}
