import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/models/models.dart';
import 'package:jplayer/src/domain/providers/providers.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';

List<LibraryItem> songsMissingFrom(
  Set<String> playlistSongIds,
  List<List<LibraryItem>> batches,
) {
  final seen = <String>{};
  return [
    for (final songs in batches)
      for (final song in songs)
        if (!playlistSongIds.contains(song.id) && seen.add(song.id)) song,
  ];
}

List<LibraryItem> playlistsToAddTo(
  List<LibraryItem> playlists,
  LibraryItem item,
) => [
  for (final playlist in playlists)
    if (!playlist.readOnly && playlist.id != item.id) playlist,
];

enum PlaylistMembership { checking, missing, adding, added }

mixin PlaylistAdding<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  static const _parallelLoads = 4;

  LibraryItem get item;

  void notify(String message);

  List<List<LibraryItem>>? _batches;
  final _contents = <String, Set<String>>{};
  final _adding = <String>{};
  final _waiting = <String>[];
  final _requested = <String>{};
  var _loading = 0;

  var _batchesFailed = false;

  bool get itemSongsFailed => _batchesFailed;

  @override
  void initState() {
    super.initState();
    unawaited(_loadBatches());
    ref.listenManual(playlistsProvider, (_, next) {
      for (final playlist in next.valueOrNull?.items ?? const <LibraryItem>[]) {
        if (!playlist.readOnly && _requested.add(playlist.id)) {
          _waiting.add(playlist.id);
        }
      }
      _pump();
    }, fireImmediately: true);
  }

  List<LibraryItem> get playlists => playlistsToAddTo(
    ref.watch(playlistsProvider).valueOrNull?.items ?? const [],
    item,
  );

  PlaylistMembership membershipOf(LibraryItem playlist) {
    if (_adding.contains(playlist.id)) return PlaylistMembership.adding;
    final batches = _batches;
    final contents = _contents[playlist.id];
    if (batches == null || contents == null) return PlaylistMembership.checking;
    final total = batches.fold(0, (sum, songs) => sum + songs.length);
    return total > 0 && songsMissingFrom(contents, batches).isEmpty
        ? PlaylistMembership.added
        : PlaylistMembership.missing;
  }

  Future<void> _loadBatches() async {
    try {
      final batches = await ref
          .read(libraryActionsProvider)
          .playlistBatchesFor(item);
      if (mounted) setState(() => _batches = batches);
    } on Object {
      if (!mounted) return;
      setState(() => _batchesFailed = true);
      notify(S.current.couldNotReadSongsOf(item.name));
    }
  }

  void _pump() {
    while (_loading < _parallelLoads && _waiting.isNotEmpty) {
      _loading++;
      unawaited(_loadContents(_waiting.removeAt(0)));
    }
  }

  Future<void> _loadContents(String playlistId) async {
    var ids = const <String>{};
    try {
      final songs = await ref
          .read(playlistSongsSourceProvider)
          .songsOf(playlistId);
      ids = {for (final song in songs) song.id};
    } on Object {
      ids = const {};
    }
    _loading--;
    if (!mounted) return;
    setState(() => _contents[playlistId] = ids);
    _pump();
  }

  Future<void> addTo(LibraryItem playlist) async {
    if (membershipOf(playlist) != PlaylistMembership.missing) return;
    if (ref.read(isOfflineProvider)) {
      notify(S.current.notAvailableOffline);
      return;
    }
    final contents = _contents[playlist.id] ?? const <String>{};
    final missing = songsMissingFrom(contents, _batches ?? const []);
    if (missing.isEmpty) {
      notify(S.current.nothingToAddFrom(item.name));
      return;
    }
    setState(() => _adding.add(playlist.id));
    final (added: _, :failed) = await ref
        .read(libraryActionsProvider)
        .addToPlaylist(playlist, [missing]);
    if (!mounted) return;
    setState(() {
      _adding.remove(playlist.id);
      if (!failed) {
        _contents[playlist.id] = {
          ...contents,
          for (final song in missing) song.id,
        };
      }
    });
    if (failed)
      notify(S.current.couldNotAddNameToPlaylist(item.name, playlist.name));
  }
}
