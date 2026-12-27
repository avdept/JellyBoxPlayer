import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';

typedef RefSearch = Future<List<RuleRef>> Function(String query);

typedef RefSearchFor = RefSearch Function(SmartField field);

enum RuleValueKind { refs, text, number, range, period, none }

bool isRatingRule(SmartRule rule) => ratingFields.contains(rule.field);

SmartField shownRuleField(SmartRule rule) =>
    isRatingRule(rule) ? SmartField.rating : rule.field;

List<SmartField> ruleFieldChoices(List<SmartField> fields, SmartRule rule) {
  final shown = shownRuleField(rule);
  final choices = [
    for (final field in fields)
      if (field == SmartField.rating || !ratingFields.contains(field)) field,
  ];
  return choices.contains(shown) ? choices : [...choices, shown];
}

List<SmartField>? ruleRatingTargets(List<SmartField> fields, SmartRule rule) {
  if (!isRatingRule(rule)) return null;
  final targets = [
    for (final field in ratingFields)
      if (fields.contains(field)) field,
  ];
  if (!targets.contains(rule.field)) targets.add(rule.field);
  return targets.length > 1 ? targets : null;
}

SmartRule ruleRatedOf(SmartRule rule, SmartField field) => SmartRule(
  field: field,
  operator: rule.operator,
  number: rule.number,
  upper: rule.upper,
);

List<RuleOperator> ruleOperatorChoices(SmartRule rule) => [
  for (final operator in RuleOperator.values)
    if (operator == rule.operator ||
        operatorsFor(rule.field).contains(operator))
      operator,
];

RuleValueKind ruleValueKind(SmartRule rule) => switch (rule.operator) {
  RuleOperator.isAnyOf || RuleOperator.isNoneOf => RuleValueKind.refs,
  RuleOperator.equals when rule.field == SmartField.title => RuleValueKind.text,
  RuleOperator.contains || RuleOperator.notContains => RuleValueKind.text,
  RuleOperator.equals ||
  RuleOperator.greaterThan ||
  RuleOperator.lessThan => RuleValueKind.number,
  RuleOperator.between => RuleValueKind.range,
  RuleOperator.inLast || RuleOperator.notInLast => RuleValueKind.period,
  RuleOperator.isEmpty ||
  RuleOperator.isNotEmpty ||
  RuleOperator.isTrue ||
  RuleOperator.isFalse => RuleValueKind.none,
};

bool ruleCountsRecentPlays(SmartRule rule) =>
    rule.field == SmartField.recentPlays &&
    switch (ruleValueKind(rule)) {
      RuleValueKind.number || RuleValueKind.range => true,
      _ => false,
    };

bool ruleNumberInMinutes(SmartRule rule) => rule.field == SmartField.duration;

String ruleNumberText(SmartRule rule, num? value) {
  if (value == null) return '';
  final shown = ruleNumberInMinutes(rule) ? value / 60 : value;
  return shown == shown.roundToDouble() ? '${shown.round()}' : '$shown';
}

num? parseRuleNumber(SmartRule rule, String text) {
  final parsed = num.tryParse(text.trim());
  if (parsed == null) return null;
  return ruleNumberInMinutes(rule) ? parsed * 60 : parsed;
}

int ruleStars(num? value) => (value ?? 3).toInt().clamp(1, 5);

SmartRule ruleWithOperator(SmartRule rule, RuleOperator operator) {
  final next = rule.withOperator(operator);
  if (!isRatingRule(next)) return next;
  return switch (ruleValueKind(next)) {
    RuleValueKind.number => next.copyWith(
      number: () => ruleStars(next.number),
    ),
    RuleValueKind.range => next.copyWith(
      number: () => ruleStars(next.number),
      upper: () => ruleStars(next.upper),
    ),
    _ => next,
  };
}

RulePeriod rulePeriodOf(SmartRule rule) => rule.period ?? RulePeriod.month;
