import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/smart_playlists/smart_evaluator.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/data/storages/smart_playlist_database.dart';
import 'package:jplayer/src/domain/models/models.dart';

class SmartPlaylistCycle implements Exception {
  const SmartPlaylistCycle();

  @override
  String toString() => 'SmartPlaylistCycle';
}

class SmartPlaylistsNotifier extends StateNotifier<List<SmartPlaylist>> {
  SmartPlaylistsNotifier(
    this._database, {
    DateTime Function()? now,
    void Function(String playlistId)? onChanged,
    Future<void> Function(String playlistId)? onRemoved,
  }) : _now = now ?? DateTime.now,
       _onChanged = onChanged,
       _onRemoved = onRemoved,
       super(const []) {
    restored = reload();
  }

  final SmartPlaylistDatabase _database;
  final DateTime Function() _now;
  final void Function(String playlistId)? _onChanged;
  final Future<void> Function(String playlistId)? _onRemoved;

  late final Future<void> restored;

  SmartPlaylist? byId(String id) {
    for (final playlist in state) {
      if (playlist.id == id) return playlist;
    }
    return null;
  }

  Future<void> reload() async {
    final List<SmartPlaylist> loaded;
    try {
      loaded = await _database.all();
    } on Object {
      return;
    }
    if (mounted) state = loaded;
  }

  Future<void> applyRemote() async {
    await restored;
    final before = {for (final p in state) p.id: p.updatedAt};
    await reload();
    final after = {for (final p in state) p.id: p.updatedAt};
    for (final MapEntry(key: id, value: updatedAt) in after.entries) {
      if (before[id] != updatedAt) _onChanged?.call(id);
    }
    for (final id in before.keys) {
      if (!after.containsKey(id)) await _onRemoved?.call(id);
    }
  }

  Future<SmartPlaylist> create({
    required String name,
    required SmartRules rules,
    SmartRefresh refresh = SmartRefresh.daily,
  }) async {
    final now = _now().toUtc();
    final playlist = SmartPlaylist(
      id: SmartPlaylist.newId(),
      name: name,
      rules: rules,
      refresh: refresh,
      createdAt: now,
      updatedAt: now,
    );
    await _store(playlist);
    return playlist;
  }

  Future<SmartPlaylist> edit(
    String id, {
    String? name,
    SmartRules? rules,
    SmartRefresh? refresh,
  }) async {
    await restored;
    final current = byId(id);
    if (current == null) throw StateError('unknown smart playlist $id');
    final playlist = current.copyWith(
      name: name,
      rules: rules,
      refresh: refresh,
      updatedAt: _now().toUtc(),
    );
    await _store(playlist);
    return playlist;
  }

  Future<void> delete(String id) async {
    await restored;
    await _database.delete(id);
    if (mounted) {
      state = [
        for (final p in state)
          if (p.id != id) p,
      ];
    }
  }

  Future<void> _store(SmartPlaylist playlist) async {
    if (_database.userId == null) throw StateError('no signed-in user');
    if (playlist.name.trim().isEmpty) {
      throw ArgumentError.value(playlist.name, 'name', 'is empty');
    }
    if (!playlist.rules.isValid) throw const InvalidSmartRules();
    await restored;
    final others = {
      for (final other in state)
        if (other.id != playlist.id) other.id: other.rules,
    };
    if (smartPlaylistsCycle(playlist.id, playlist.rules, others)) {
      throw const SmartPlaylistCycle();
    }
    await _database.save(playlist);
    if (mounted) {
      state =
          [
            for (final p in state)
              if (p.id != playlist.id) p,
            playlist,
          ]..sort(
            (a, b) => switch (a.createdAt.compareTo(b.createdAt)) {
              0 => a.id.compareTo(b.id),
              final order => order,
            },
          );
    }
    _onChanged?.call(playlist.id);
  }
}
