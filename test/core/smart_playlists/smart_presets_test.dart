import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/smart_playlists/smart_presets.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

void main() {
  test('every preset can be saved and survives a JSON round trip', () {
    for (final preset in smartPresets) {
      expect(preset.rules.isValid, isTrue, reason: preset.name);
      expect(
        SmartRules.fromJson(preset.rules.toJson()).toJson(),
        preset.rules.toJson(),
        reason: preset.name,
      );
    }
  });

  test(
    'a new rule for any field starts with an operator that field allows',
    () {
      for (final field in SmartField.values) {
        final rule = SmartRule.initial(field);
        expect(operatorsFor(field), contains(rule.operator), reason: '$field');
      }
    },
  );

  test('switching operator keeps values that still apply, drops the rest', () {
    const rule = SmartRule(
      field: SmartField.artist,
      operator: RuleOperator.isAnyOf,
      refs: [RuleRef(id: 'a1', name: 'Bjork')],
    );

    expect(rule.withOperator(RuleOperator.isNoneOf).refs, rule.refs);
    final contains = rule.withOperator(RuleOperator.contains);
    expect(contains.refs, isEmpty);
    expect(contains.isValid, isFalse);

    const year = SmartRule(
      field: SmartField.year,
      operator: RuleOperator.between,
      number: 1990,
      upper: 1999,
    );
    final after = year.withOperator(RuleOperator.greaterThan);
    expect(after.number, 1990);
    expect(after.upper, isNull);
    expect(after.isValid, isTrue);
  });
}
