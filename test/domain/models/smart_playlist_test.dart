import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

void main() {
  final defined = DateTime.utc(2026, 12, 1, 8);

  SmartPlaylist playlist(SmartRefresh refresh) => SmartPlaylist(
    id: 'jellybox:smart:a',
    name: 'A',
    rules: const SmartRules(),
    refresh: refresh,
    createdAt: defined,
    updatedAt: defined,
  );

  SmartSnapshot snapshot(
    DateTime at, {
    String? libraryId,
    DateTime? definedAt,
  }) => SmartSnapshot(
    playlistId: 'jellybox:smart:a',
    songs: const [],
    seed: 1,
    refreshedAt: at,
    definedAt: definedAt ?? defined,
    libraryId: libraryId,
  );

  bool current(SmartRefresh refresh, SmartSnapshot snap, DateTime now) =>
      snap.isCurrentFor(playlist(refresh), libraryId: null, now: now);

  test('each refresh setting decides when the stored songs go stale', () {
    final at = DateTime(2026, 12, 2, 9);

    expect(
      current(
        SmartRefresh.live,
        snapshot(at),
        at.add(const Duration(seconds: 30)),
      ),
      isTrue,
    );
    expect(
      current(
        SmartRefresh.live,
        snapshot(at),
        at.add(const Duration(minutes: 2)),
      ),
      isFalse,
    );
    expect(
      current(SmartRefresh.daily, snapshot(at), DateTime(2026, 12, 2, 23, 59)),
      isTrue,
    );
    expect(
      current(SmartRefresh.daily, snapshot(at), DateTime(2026, 12, 3, 0, 1)),
      isFalse,
    );
    expect(
      current(
        SmartRefresh.weekly,
        snapshot(at),
        at.add(const Duration(days: 6)),
      ),
      isTrue,
    );
    expect(
      current(
        SmartRefresh.weekly,
        snapshot(at),
        at.add(const Duration(days: 7)),
      ),
      isFalse,
    );
    expect(
      current(
        SmartRefresh.manual,
        snapshot(at),
        at.add(const Duration(days: 400)),
      ),
      isTrue,
    );
  });

  test('edited rules or another library make the songs stale at once', () {
    final at = DateTime(2026, 12, 2, 9);

    expect(
      current(
        SmartRefresh.manual,
        snapshot(at, definedAt: defined.subtract(const Duration(hours: 1))),
        at,
      ),
      isFalse,
    );
    expect(
      current(SmartRefresh.manual, snapshot(at, libraryId: 'music'), at),
      isFalse,
    );
  });

  test('a cycle is found through other smart playlists', () {
    SmartRules inPlaylist(String id) => SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.playlist,
            operator: RuleOperator.isAnyOf,
            refs: [RuleRef(id: id, name: id)],
          ),
        ],
      ),
    );

    final others = {'b': inPlaylist('c'), 'c': inPlaylist('a')};

    expect(smartPlaylistsCycle('a', inPlaylist('b'), others), isTrue);
    expect(smartPlaylistsCycle('a', inPlaylist('server-1'), others), isFalse);
    expect(smartPlaylistsCycle('a', inPlaylist('a'), const {}), isTrue);
  });
}
