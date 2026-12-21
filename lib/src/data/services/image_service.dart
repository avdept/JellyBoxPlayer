import 'dart:io' show File;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/downloads/download_paths.dart';
import 'package:jplayer/src/data/backend/media_server_client.dart';
import 'package:jplayer/src/data/backend/stream_source.dart';
import 'package:jplayer/src/data/services/artwork_cache.dart';
import 'package:jplayer/src/data/services/fallback_image.dart';
import 'package:jplayer/src/domain/models/models.dart';

class ImageService {
  ImageService({
    required MediaServerClient Function() client,
    BaseCacheManager Function()? cacheManager,
    File? Function(LibraryItem item)? customCover,
  }) : _client = client,
       _cacheManager = cacheManager,
       _customCover = customCover;

  final MediaServerClient Function() _client;
  final BaseCacheManager Function()? _cacheManager;
  final File? Function(LibraryItem item)? _customCover;

  Uri? itemUri(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
  }) {
    if (kind == ImageKind.backdrop) {
      if (!item.images.hasBackdrop) return null;
      return _client().imageUri(item, kind: kind, size: size);
    }

    if (item.kind == ItemKind.playlist) {
      final custom = _customCover?.call(item);
      if (custom != null) return custom.uri;
    }
    final cover = UserPlaylist.of(item.id)?.cover;
    if (cover != null) return assetUri(cover);
    final downloaded = DownloadPaths.coverFile(item.albumId ?? item.id);
    if (downloaded != null) return downloaded.uri;
    if (!item.images.hasCover) return null;

    return _client().imageUri(item, kind: kind, size: size);
  }

  Uri? serverImageUri(LibraryItem item, {int? size}) =>
      _client().imageUri(item, size: size);

  ImageProvider? itemImageOrNull(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
  }) {
    final full = itemUri(item, kind: kind);
    if (size == null) return _imageOf(full);
    return _withFallback(itemUri(item, kind: kind, size: size), full);
  }

  ImageProvider itemImage(
    LibraryItem item, {
    ImageKind kind = ImageKind.primary,
    int? size,
    String fallback = Images.album,
  }) => itemImageOrNull(item, kind: kind, size: size) ?? AssetImage(fallback);

  Uri? songArtUri(LibraryItem song, {LibraryItem? album, int? size}) =>
      itemUri(song, size: size) ??
      (album != null && album.id == song.albumId
          ? itemUri(album, size: size)
          : null);

  static const thumbnailSizes = [128, 256];

  static int? sizeFor(double logicalSide, double devicePixelRatio) {
    final pixels = logicalSide * devicePixelRatio;
    for (final size in thumbnailSizes) {
      if (pixels <= size) return size;
    }
    return null;
  }

  static int? displaySize(BuildContext context, double logicalSide) =>
      sizeFor(logicalSide, MediaQuery.devicePixelRatioOf(context));

  static Uri assetUri(String asset) =>
      Uri(scheme: 'asset', host: '', path: '/$asset');

  ImageProvider? artworkImageOrNull(Uri? uri, {int? size}) {
    if (uri == null || !_isRemote(uri) || size == null) return _imageOf(uri);
    return _withFallback(_client().resizedImageUri(uri, size), uri);
  }

  ImageProvider artworkImage(
    Uri? uri, {
    int? size,
    String fallback = Images.album,
  }) => artworkImageOrNull(uri, size: size) ?? AssetImage(fallback);

  static bool _isRemote(Uri uri) =>
      uri.isScheme('http') || uri.isScheme('https');

  ImageProvider? _withFallback(Uri? sized, Uri? full) {
    if (sized == null || full == null || sized == full || !_isRemote(sized)) {
      return _imageOf(sized ?? full);
    }
    return FallbackImage(_imageOf(sized)!, _imageOf(full)!);
  }

  ImageProvider? _imageOf(Uri? uri) {
    if (uri == null) return null;
    if (uri.isScheme('file')) return FileImage(File.fromUri(uri));
    if (uri.isScheme('asset')) return AssetImage(uri.path.substring(1));
    final url = uri.toString();
    return CachedNetworkImageProvider(
      url,
      cacheKey: ArtworkCache.cacheKeyFor(url),
      cacheManager: _cacheManager?.call(),
    );
  }
}
