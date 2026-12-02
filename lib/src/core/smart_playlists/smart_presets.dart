import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

class SmartPreset {
  const SmartPreset({
    required this.name,
    required this.rules,
    this.needsRatings = false,
  });

  final String name;
  final SmartRules rules;
  final bool needsRatings;
}

const _month = RulePeriod(30, PeriodUnit.days);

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
            period: _month,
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
            period: _month,
          ),
        ],
      ),
      sort: SmartSort(
        SmartSortField.recentPlays,
        descending: true,
        window: _month,
      ),
      maxSongs: 50,
    ),
  ),
  SmartPreset(
    name: 'Top rated',
    needsRatings: true,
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
