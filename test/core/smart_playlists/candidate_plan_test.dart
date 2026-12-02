import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/candidate_plan.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

void main() {
  final now = DateTime.utc(2026, 12, 2);
  const mediaBrowser = PlannerSupport(
    songScanSorts: {
      ScanOrder.dateAdded,
      ScanOrder.lastPlayed,
      ScanOrder.playCount,
    },
    songArtistFilter: true,
    songPlayedFilter: true,
  );
  const subsonic = PlannerSupport();
  const rock = RuleRef(id: 'g1', name: 'Rock');
  const jazz = RuleRef(id: 'g2', name: 'Jazz');
  const artist = RuleRef(id: 'ar1', name: 'Portishead');

  CandidatePlan plan(RuleGroup root, [PlannerSupport support = mediaBrowser]) =>
      planCandidates(SmartRules(root: root), support, now: now);

  const genre = SmartRule(
    field: SmartField.genre,
    operator: RuleOperator.isAnyOf,
    refs: [rock, jazz],
  );
  const byArtist = SmartRule(
    field: SmartField.artist,
    operator: RuleOperator.isAnyOf,
    refs: [artist],
  );
  const addedThisMonth = SmartRule(
    field: SmartField.dateAdded,
    operator: RuleOperator.inLast,
    period: RulePeriod(1, PeriodUnit.months),
  );
  const shortSongs = SmartRule(
    field: SmartField.duration,
    operator: RuleOperator.lessThan,
    number: 120,
  );

  test('"all" fetches only the cheapest narrowing rule', () {
    final sources = plan(
      const RuleGroup(children: [genre, byArtist, shortSongs]),
    ).sources!;

    expect(sources, [isA<ArtistSongs>()]);
  });

  test('"any" fetches every branch, one query per picked value', () {
    final sources = plan(
      const RuleGroup(match: RuleMatch.any, children: [genre, addedThisMonth]),
    ).sources!;

    expect(sources.map((s) => s.runtimeType), [
      GenreSongs,
      GenreSongs,
      ScannedSongs,
    ]);
    final scan = sources.last as ScannedSongs;
    expect(scan.order, ScanOrder.dateAdded);
    expect(scan.since, DateTime.utc(2026, 11, 2));
  });

  test('"any" with a branch the server cannot narrow scans everything', () {
    expect(
      plan(
        const RuleGroup(match: RuleMatch.any, children: [genre, shortSongs]),
      ).scansEverything,
      isTrue,
    );
  });

  test('a group inside "all" competes as one unit', () {
    final sources = plan(
      const RuleGroup(
        children: [
          shortSongs,
          RuleGroup(match: RuleMatch.any, children: [genre, byArtist]),
        ],
      ),
    ).sources!;

    expect(sources.map((s) => s.runtimeType), [
      GenreSongs,
      GenreSongs,
      ArtistSongs,
    ]);
  });

  test('Subsonic has no sorted scans or track-artist filter', () {
    expect(
      plan(
        const RuleGroup(children: [addedThisMonth]),
        subsonic,
      ).scansEverything,
      isTrue,
    );
    expect(
      plan(const RuleGroup(children: [byArtist]), subsonic).scansEverything,
      isTrue,
    );
    expect(
      plan(
        const RuleGroup(
          children: [
            SmartRule(
              field: SmartField.albumArtist,
              operator: RuleOperator.isAnyOf,
              refs: [artist],
            ),
          ],
        ),
        subsonic,
      ).sources,
      [isA<ArtistSongs>()],
    );
  });

  test('"played in the last" also pulls locally played songs', () {
    final sources = plan(
      const RuleGroup(
        children: [
          SmartRule(
            field: SmartField.lastPlayed,
            operator: RuleOperator.inLast,
            period: RulePeriod(7, PeriodUnit.days),
          ),
        ],
      ),
    ).sources!;

    expect(sources.map((s) => s.runtimeType), [
      ScannedSongs,
      LocallyPlayedSongs,
    ]);
    expect((sources.last as LocallyPlayedSongs).minPlays, 1);
  });

  test('play counts: above zero scans by count, zero asks for unplayed', () {
    final many =
        plan(
              const RuleGroup(
                children: [
                  SmartRule(
                    field: SmartField.playCount,
                    operator: RuleOperator.greaterThan,
                    number: 10,
                  ),
                ],
              ),
            ).sources!.single
            as ScannedSongs;
    expect(many.order, ScanOrder.playCount);
    expect(many.minPlayCount, 11);

    final never =
        plan(
              const RuleGroup(
                children: [
                  SmartRule(
                    field: SmartField.playCount,
                    operator: RuleOperator.equals,
                    number: 0,
                  ),
                ],
              ),
            ).sources!.single
            as PlayedSongs;
    expect(never.played, isFalse);
  });

  test('local plays narrow only when at least one play is required', () {
    const month = RulePeriod(1, PeriodUnit.months);
    final atLeastThree =
        plan(
              const RuleGroup(
                children: [
                  SmartRule(
                    field: SmartField.recentPlays,
                    operator: RuleOperator.greaterThan,
                    number: 2,
                    period: month,
                  ),
                ],
              ),
            ).sources!.single
            as LocallyPlayedSongs;
    expect(atLeastThree.minPlays, 3);

    expect(
      plan(
        const RuleGroup(
          children: [
            SmartRule(
              field: SmartField.recentPlays,
              operator: RuleOperator.lessThan,
              number: 2,
              period: month,
            ),
          ],
        ),
      ).scansEverything,
      isTrue,
    );
  });
}
