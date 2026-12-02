import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

void main() {
  const rock = RuleRef(id: 'g1', name: 'Rock');
  const month = RulePeriod(1, PeriodUnit.months);

  const rules = SmartRules(
    root: RuleGroup(
      children: [
        SmartRule(
          field: SmartField.genre,
          operator: RuleOperator.isAnyOf,
          refs: [rock],
        ),
        RuleGroup(
          match: RuleMatch.any,
          children: [
            SmartRule(
              field: SmartField.favourite,
              operator: RuleOperator.isTrue,
            ),
            SmartRule(
              field: SmartField.recentPlays,
              operator: RuleOperator.greaterThan,
              number: 3,
              period: month,
            ),
          ],
        ),
      ],
    ),
    sort: SmartSort(SmartSortField.dateAdded, descending: true),
    maxSongs: 50,
    maxPerArtist: 2,
  );

  test('rules survive a JSON round trip, groups included', () {
    final json = rules.toJson();
    final restored = SmartRules.fromJson(json);

    expect(restored.toJson(), json);
    expect(restored.root.children[1], isA<RuleGroup>());
    expect(restored.root.depth, 2);
    expect(restored.playWindows, {month});
  });

  test('a newer format version or an unknown field is refused', () {
    expect(
      () => SmartRules.fromJson({...rules.toJson(), 'v': 2}),
      throwsFormatException,
    );
    final unknownField = rules.toJson();
    (unknownField['root'] as Map<String, dynamic>)['rules'] = [
      {'field': 'skips', 'op': 'greaterThan', 'number': 1},
    ];
    expect(() => SmartRules.fromJson(unknownField), throwsFormatException);
  });

  test('a rule is valid only with the value its operator needs', () {
    expect(rules.isValid, isTrue);
    expect(
      const SmartRule(
        field: SmartField.genre,
        operator: RuleOperator.isAnyOf,
      ).isValid,
      isFalse,
    );
    expect(
      const SmartRule(
        field: SmartField.year,
        operator: RuleOperator.between,
        number: 2000,
        upper: 1990,
      ).isValid,
      isFalse,
    );
    expect(
      const SmartRule(
        field: SmartField.favourite,
        operator: RuleOperator.greaterThan,
        number: 1,
      ).isValid,
      isFalse,
    );
    expect(
      const SmartRule(
        field: SmartField.recentPlays,
        operator: RuleOperator.greaterThan,
        number: 1,
      ).isValid,
      isFalse,
    );
    expect(const SmartRules(maxSongs: 0).isValid, isFalse);
  });

  test(
    'a month period goes back by calendar month, clamped to its last day',
    () {
      expect(
        month.startBefore(DateTime.utc(2026, 3, 31, 12)),
        DateTime.utc(2026, 2, 28, 12),
      );
      expect(
        const RulePeriod(
          2,
          PeriodUnit.weeks,
        ).startBefore(DateTime.utc(2026, 3, 15)),
        DateTime.utc(2026, 3),
      );
    },
  );
}
