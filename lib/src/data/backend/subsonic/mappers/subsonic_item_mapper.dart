import 'dart:math';

import 'package:jplayer/src/data/dto/subsonic/subsonic_dto.dart';
import 'package:jplayer/src/domain/models/models.dart';

const subsonicAlbumArtPrefix = 'al-';
const subsonicArtistArtPrefix = 'ar-';
const subsonicPlaylistArtPrefix = 'pl-';

final _typedId = RegExp(r'^[a-z_]+-\d+$');

String subsonicArtIdFor(String id, {required String prefix}) =>
    _typedId.hasMatch(id) ? id : '$prefix$id';

const _maxAacKbpsPerChannel = 160;

String _mp4Codec({
  int? bitDepth,
  int? bitRate,
  int? sampleRate,
  int? channels,
}) {
  if ((bitDepth ?? 0) <= 0) return 'aac';
  if (bitRate == null || bitRate <= 0) return 'alac';
  final channelCount = channels == null || channels <= 0 ? 2 : channels;
  final rateScale = sampleRate == null || sampleRate <= 0
      ? 1.0
      : min(1.0, sampleRate / 44100);
  final maxAacKbps = _maxAacKbpsPerChannel * channelCount * rateScale;
  return bitRate <= maxAacKbps ? 'aac' : 'alac';
}

String? subsonicCodecForSuffix(
  String? suffix, {
  int? bitDepth,
  int? bitRate,
  int? sampleRate,
  int? channels,
}) {
  final normalized = suffix?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) return null;
  return switch (normalized) {
    'mp3' => 'mp3',
    'flac' => 'flac',
    'wav' || 'wave' || 'aiff' || 'aif' => 'pcm',
    'ogg' || 'oga' => 'vorbis',
    'opus' => 'opus',
    'aac' => 'aac',
    'm4a' || 'm4b' || 'mp4' => _mp4Codec(
      bitDepth: bitDepth,
      bitRate: bitRate,
      sampleRate: sampleRate,
      channels: channels,
    ),
    'wv' => 'wavpack',
    'dsf' || 'dff' => 'dsd',
    _ => normalized,
  };
}

final _htmlTag = RegExp(r'<[^>]+>');

const _htmlEntities = <String, String>{
  '&amp;': '&',
  '&quot;': '"',
  '&#39;': "'",
  '&apos;': "'",
  '&lt;': '<',
  '&gt;': '>',
  '&nbsp;': ' ',
};

String? subsonicPlainText(String? html) {
  if (html == null) return null;
  var text = html.replaceAll(_htmlTag, '');
  for (final entry in _htmlEntities.entries) {
    text = text.replaceAll(entry.key, entry.value);
  }
  return _presence(text);
}

String subsonicPlaylistEntryId(int index, String songId) => '$index:$songId';

({int index, String songId})? subsonicPlaylistEntryOf(String entryId) {
  final separator = entryId.indexOf(':');
  if (separator <= 0) return null;
  final index = int.tryParse(entryId.substring(0, separator));
  if (index == null || index < 0) return null;
  return (index: index, songId: entryId.substring(separator + 1));
}

String? _presence(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

List<ArtistRef> _artistRefs(
  List<SubsonicArtistRefDTO> refs, {
  String? fallbackId,
  String? fallbackName,
}) {
  final resolved = [
    for (final ref in refs)
      if (ref.id.isNotEmpty && ref.name.isNotEmpty)
        ArtistRef(id: ref.id, name: ref.name),
  ];
  if (resolved.isNotEmpty) return resolved;
  final id = _presence(fallbackId);
  final name = _presence(fallbackName);
  if (id == null || name == null) return const [];
  return [ArtistRef(id: id, name: name)];
}

List<String> _genreNames(List<SubsonicNamedDTO> genres, String? fallback) {
  final names = [for (final genre in genres) ?_presence(genre.name)];
  if (names.isNotEmpty) return names;
  final single = _presence(fallback);
  return single == null ? const [] : [single];
}

Map<String, String> _externalIds(String key, String? musicBrainzId) {
  final id = _presence(musicBrainzId);
  return id == null ? const {} : {key: id};
}

PlaybackUserData _userData({
  required int playCount,
  required String? starred,
  int? userRating,
  String? played,
}) => PlaybackUserData(
  playCount: playCount,
  played: playCount > 0,
  isFavorite: _presence(starred) != null,
  rating: (userRating ?? 0).clamp(0, 5),
  lastPlayed: _date(played),
);

DateTime? _date(String? value) {
  final present = _presence(value);
  return present == null ? null : DateTime.tryParse(present)?.toUtc();
}

extension SubsonicChildMapping on SubsonicChildDTO {
  LibraryItem toLibraryItem({
    String? playlistItemId,
    int? indexNumber,
    bool lyricsAvailable = true,
    SubsonicDiscTitleDTO? discTitle,
  }) {
    final container = _presence(suffix);
    final resolvedAlbumId = _presence(albumId);
    return LibraryItem(
      id: id,
      name: title,
      kind: ItemKind.song,
      indexNumber: indexNumber ?? track ?? 0,
      discNumber: discNumber,
      discTitle: _presence(discTitle?.title),
      discCoverArt: _presence(discTitle?.coverArt),
      duration: Duration(seconds: duration ?? 0),
      path: path,
      playlistItemId: playlistItemId,
      productionYear: year,
      albumId: resolvedAlbumId,
      albumName: album,
      albumArtist:
          _presence(displayAlbumArtist) ??
          albumArtists.firstOrNull?.name ??
          _presence(artist),
      albumArtists: _artistRefs(
        albumArtists,
        fallbackId: artistId,
        fallbackName: artist,
      ),
      artists: _artistRefs(artists, fallbackId: artistId, fallbackName: artist),
      genres: _genreNames(genres, genre),
      images: ImageRefs(
        primary: _presence(coverArt),
        albumPrimary: resolvedAlbumId == null
            ? null
            : '$subsonicAlbumArtPrefix$resolvedAlbumId',
      ),
      hasLyrics: lyricsAvailable,
      dateAdded: created?.toUtc(),
      userData: _userData(
        playCount: playCount,
        starred: starred,
        userRating: userRating,
        played: played,
      ),
      audioSources: [
        AudioSourceInfo(
          container: container,
          codec: subsonicCodecForSuffix(
            container,
            bitDepth: bitDepth,
            bitRate: bitRate,
            sampleRate: samplingRate,
            channels: channelCount,
          ),
          bitRate: bitRate == null ? null : bitRate! * 1000,
          sampleRate: samplingRate,
          bitDepth: (bitDepth ?? 0) > 0 ? bitDepth : null,
          channels: channelCount,
        ),
      ],
      externalIds: _externalIds(
        ExternalIdProvider.musicBrainzRecording,
        musicBrainzId,
      ),
      gain: _gain(replayGain?.trackGain),
      albumGain: _gain(replayGain?.albumGain),
    );
  }
}

double? _gain(double? value) => value == null || value == 0 ? null : value;

extension SubsonicAlbumMapping on SubsonicAlbumDTO {
  LibraryItem toLibraryItem() {
    final albumArtists = _artistRefs(
      artists,
      fallbackId: artistId,
      fallbackName: artist,
    );
    return LibraryItem(
      id: id,
      name: name,
      kind: ItemKind.album,
      duration: Duration(seconds: duration ?? 0),
      songCount: songCount > 0 ? songCount : null,
      productionYear: year,
      originalReleaseDate: originalReleaseDate,
      releaseTypes: releaseTypes,
      albumId: id,
      albumName: name,
      albumArtist: _presence(displayArtist) ?? _presence(artist),
      albumArtists: albumArtists,
      artists: albumArtists,
      genres: _genreNames(genres, genre),
      images: ImageRefs(
        primary:
            _presence(coverArt) ??
            subsonicArtIdFor(id, prefix: subsonicAlbumArtPrefix),
      ),
      userData: _userData(
        playCount: playCount,
        starred: starred,
        userRating: userRating,
      ),
      externalIds: _externalIds(
        ExternalIdProvider.musicBrainzAlbum,
        musicBrainzId,
      ),
    );
  }
}

extension SubsonicArtistMapping on SubsonicArtistDTO {
  LibraryItem toLibraryItem() => LibraryItem(
    id: id,
    name: name,
    kind: ItemKind.artist,
    images: ImageRefs(
      primary:
          _presence(coverArt) ??
          subsonicArtIdFor(id, prefix: subsonicArtistArtPrefix),
      backdrops: [?_presence(artistImageUrl)],
    ),
    userData: _userData(playCount: 0, starred: starred, userRating: userRating),
    externalIds: _externalIds(
      ExternalIdProvider.musicBrainzArtist,
      musicBrainzId,
    ),
  );
}

extension SubsonicPlaylistMapping on SubsonicPlaylistDTO {
  LibraryItem toLibraryItem() => LibraryItem(
    id: id,
    name: name,
    kind: ItemKind.playlist,
    duration: Duration(seconds: duration ?? 0),
    overview: _presence(comment),
    images: ImageRefs(
      primary:
          _presence(coverArt) ??
          subsonicArtIdFor(id, prefix: subsonicPlaylistArtPrefix),
    ),
    readOnly: readonly,
  ).withMoodName();
}

extension SubsonicGenreMapping on SubsonicGenreDTO {
  LibraryItem toLibraryItem() =>
      LibraryItem(id: value, name: value, kind: ItemKind.genre);
}

extension SubsonicMusicFolderMapping on SubsonicMusicFolderDTO {
  LibraryItem toLibraryItem() => LibraryItem(
    id: id,
    name: name,
    kind: ItemKind.library,
    collectionType: 'music',
  );
}
