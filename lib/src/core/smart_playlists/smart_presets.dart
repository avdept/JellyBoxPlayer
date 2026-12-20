import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

class SmartPreset {
  const SmartPreset({
    required String Function() name,
    required this.rules,
  }) : _name = name;

  final String Function() _name;
  final SmartRules rules;

  String get name => _name();

  bool get needsRatings =>
      rules.sort.field == SmartSortField.rating ||
      rules.root.allRules.any((rule) => rule.field == SmartField.rating);
}

const smartPresets = [
  SmartPreset(
    name: _neverPlayed,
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
    name: _recentlyAdded,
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
    name: _forgottenFavourites,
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
    name: _mostPlayedThisMonth,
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
    name: _topRated,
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

String _neverPlayed() => S.current.smartPresetNeverPlayed;

String _recentlyAdded() => S.current.recentlyAdded;

String _forgottenFavourites() => S.current.smartPresetForgottenFavourites;

String _mostPlayedThisMonth() => S.current.smartPresetMostPlayedThisMonth;

String _topRated() => S.current.smartPresetTopRated;
