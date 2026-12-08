import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

class SmartPreset {
  const SmartPreset({
    required this.name,
    required this.rules,
  });

  final String name;
  final SmartRules rules;

  bool get needsRatings =>
      rules.sort.field == SmartSortField.rating ||
      rules.root.allRules.any((rule) => rule.field == SmartField.rating);
}

const smartPresets = [
  SmartPreset(
    name: 'Never played',
    rules: SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.lastPlayed,
            operator: RuleOperator.isEmpty,
          ),
        ],
      ),
      maxSongs: 100,
    ),
  ),
  SmartPreset(
    name: 'Recently added',
    rules: SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.dateAdded,
            operator: RuleOperator.inLast,
            period: RulePeriod.month,
          ),
        ],
      ),
      sort: SmartSort(SmartSortField.dateAdded, descending: true),
    ),
  ),
  SmartPreset(
    name: 'Forgotten favourites',
    rules: SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(field: SmartField.favourite, operator: RuleOperator.isTrue),
          SmartRule(
            field: SmartField.lastPlayed,
            operator: RuleOperator.notInLast,
            period: RulePeriod(6, PeriodUnit.months),
          ),
        ],
      ),
      maxSongs: 100,
    ),
  ),
  SmartPreset(
    name: 'Most played this month',
    rules: SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.recentPlays,
            operator: RuleOperator.greaterThan,
            number: 1,
            period: RulePeriod.month,
          ),
        ],
      ),
      sort: SmartSort(
        SmartSortField.recentPlays,
        descending: true,
        window: RulePeriod.month,
      ),
      maxSongs: 50,
    ),
  ),
  SmartPreset(
    name: 'Top rated',
    rules: SmartRules(
      root: RuleGroup(
        children: [
          SmartRule(
            field: SmartField.rating,
            operator: RuleOperator.greaterThan,
            number: 3,
          ),
        ],
      ),
      sort: SmartSort(SmartSortField.rating, descending: true),
    ),
  ),
];
