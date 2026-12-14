import 'package:flutter/foundation.dart';

@immutable
class CompanionInfo {
  const CompanionInfo({
    required this.id,
    required this.name,
    required this.version,
    required this.canImport,
    this.step = '',
    this.device,
  });

  factory CompanionInfo.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    return CompanionInfo(
      id: _string(json['id']),
      name: _string(json['name']),
      version: _string(json['version']),
      canImport: json['can_import'] == true,
      step: _string(json['step']),
      device: user is Map<String, dynamic> ? _nullable(user['device']) : null,
    );
  }

  final String id;
  final String name;
  final String version;
  final bool canImport;
  final String step;
  final String? device;

  bool get paired => device != null;
}

@immutable
class PairingRequest {
  const PairingRequest({
    required this.id,
    required this.code,
    required this.secret,
    required this.expiresAt,
  });

  factory PairingRequest.fromJson(Map<String, dynamic> json) => PairingRequest(
    id: _string(json['id']),
    code: _string(json['code']),
    secret: _string(json['secret']),
    expiresAt:
        DateTime.tryParse(_string(json['expires_at'])) ??
        DateTime.now().add(const Duration(minutes: 10)),
  );

  final String id;
  final String code;
  final String secret;
  final DateTime expiresAt;

  String get displayCode =>
      code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
}

abstract final class CompanionJobState {
  static const analysing = 'analysing';
  static const review = 'needs_review';
  static const done = 'done';
  static const failed = 'failed';
}

abstract final class CompanionAlbumState {
  static const queued = 'queued';
  static const processing = 'processing';
  static const placing = 'placing';
  static const waitingLibrary = 'waiting_library';
  static const done = 'done';
  static const skipped = 'skipped';
  static const failed = 'failed';
}

enum CompanionMatch { exact, check, none, error, pending }

@immutable
class CompanionAlbum {
  const CompanionAlbum({
    required this.index,
    required this.title,
    required this.artist,
    required this.trackCount,
    this.year = '',
    this.state = '',
    this.progress = 0,
    this.error = '',
    this.fix = '',
    this.match = CompanionMatch.none,
    this.existing = '',
    this.coverRev = 0,
    this.hasCover = false,
  });

  factory CompanionAlbum.fromJson(int index, Map<String, dynamic> json) {
    final shown = _map(json['shown']) ?? _map(json['preview']) ?? const {};
    final tracks = shown['tracks'];
    final match = _map(json['match']);
    return CompanionAlbum(
      index: index,
      title: _string(shown['title']),
      artist: _string(shown['artist']),
      year: _string(shown['year']),
      trackCount: tracks is List ? tracks.length : 0,
      state: _string(json['state']),
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      error: _string(json['error']),
      fix: _string(json['fix']),
      match: json['matching'] == true
          ? CompanionMatch.pending
          : switch (match?['status']) {
              'exact' => CompanionMatch.exact,
              'check' => CompanionMatch.check,
              'error' => CompanionMatch.error,
              _ => CompanionMatch.none,
            },
      existing: _string(json['existing']),
      coverRev: (json['cover_rev'] as num?)?.toInt() ?? 0,
      hasCover:
          _string(json['local_cover']).isNotEmpty ||
          _string(json['match_cover']).isNotEmpty,
    );
  }

  final int index;
  final String title;
  final String artist;
  final String year;
  final int trackCount;
  final String state;
  final double progress;
  final String error;
  final String fix;
  final CompanionMatch match;
  final String existing;
  final int coverRev;
  final bool hasCover;

  bool get canAdd =>
      match != CompanionMatch.pending &&
      (state.isEmpty ||
          state == CompanionAlbumState.failed ||
          state == CompanionAlbumState.waitingLibrary);

  bool get canSkip => state.isEmpty || state == CompanionAlbumState.failed;

  bool get busy =>
      state == CompanionAlbumState.queued ||
      state == CompanionAlbumState.processing ||
      state == CompanionAlbumState.placing;

  bool get isDuplicate => existing.isNotEmpty && canAdd;
}

@immutable
class CompanionJob {
  const CompanionJob({
    required this.id,
    required this.state,
    required this.albums,
    required this.createdAt,
    DateTime? updatedAt,
    this.error = '',
    this.ignored = const [],
  }) : updatedAt = updatedAt ?? createdAt;

  factory CompanionJob.fromJson(Map<String, dynamic> json) {
    final albums = json['albums'];
    final ignored = json['ignored'];
    return CompanionJob(
      id: _string(json['id']),
      state: _string(json['state']),
      error: _string(json['error']),
      createdAt:
          DateTime.tryParse(_string(json['created_at'])) ?? DateTime.now(),
      updatedAt: DateTime.tryParse(_string(json['updated_at'])),
      ignored: ignored is List ? [for (final i in ignored) '$i'] : const [],
      albums: albums is List
          ? [
              for (final (i, a) in albums.indexed)
                if (a is Map<String, dynamic>) CompanionAlbum.fromJson(i, a),
            ]
          : const [],
    );
  }

  final String id;
  final String state;
  final String error;
  final List<CompanionAlbum> albums;
  final List<String> ignored;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get analysing => state == CompanionJobState.analysing;
  bool get finished =>
      state == CompanionJobState.done || state == CompanionJobState.failed;
}

String _string(Object? value) => value is String ? value : '';

String? _nullable(Object? value) =>
    value is String && value.isNotEmpty ? value : null;

Map<String, dynamic>? _map(Object? value) =>
    value is Map<String, dynamic> ? value : null;
