import 'package:flutter/foundation.dart';

enum RuleMatch { all, any }

enum SmartField {
  title,
  artist,
  albumArtist,
  album,
  genre,
  year,
  duration,
  codec,
  favourite,
  rating,
  albumRating,
  artistRating,
  playCount,
  lastPlayed,
  dateAdded,
  playlist,
  recentPlays,
}

enum RuleOperator {
  isAnyOf,
  isNoneOf,
  equals,
  contains,
  notContains,
  greaterThan,
  lessThan,
  between,
  inLast,
  notInLast,
  isEmpty,
  isNotEmpty,
  isTrue,
  isFalse,
}

enum PeriodUnit { days, weeks, months }

enum RatedSet { album, artist }

const List<SmartField> ratingFields = [
  SmartField.rating,
  SmartField.albumRating,
  SmartField.artistRating,
];

RatedSet? ratedSetOf(SmartField field) => switch (field) {
  SmartField.albumRating => RatedSet.album,
  SmartField.artistRating => RatedSet.artist,
  _ => null,
};

enum SmartSortField {
  title,
  artist,
  album,
  year,
  duration,
  playCount,
  lastPlayed,
  dateAdded,
  rating,
  recentPlays,
  random,
}

const Set<RuleOperator> _numberOperators = {
  RuleOperator.equals,
  RuleOperator.greaterThan,
  RuleOperator.lessThan,
  RuleOperator.between,
};

Set<RuleOperator> operatorsFor(SmartField field) => switch (field) {
  SmartField.title => const {
    RuleOperator.equals,
    RuleOperator.contains,
    RuleOperator.notContains,
  },
  SmartField.artist || SmartField.albumArtist || SmartField.album => const {
    RuleOperator.isAnyOf,
    RuleOperator.isNoneOf,
    RuleOperator.contains,
    RuleOperator.notContains,
  },
  SmartField.genre => const {
    RuleOperator.isAnyOf,
    RuleOperator.isNoneOf,
    RuleOperator.contains,
    RuleOperator.notContains,
    RuleOperator.isEmpty,
  },
  SmartField.codec || SmartField.playlist => const {
    RuleOperator.isAnyOf,
    RuleOperator.isNoneOf,
  },
  SmartField.year ||
  SmartField.rating ||
  SmartField.albumRating ||
  SmartField.artistRating => {
    ..._numberOperators,
    RuleOperator.isEmpty,
    RuleOperator.isNotEmpty,
  },
  SmartField.duration ||
  SmartField.playCount ||
  SmartField.recentPlays => _numberOperators,
  SmartField.favourite => const {RuleOperator.isTrue, RuleOperator.isFalse},
  SmartField.lastPlayed || SmartField.dateAdded => const {
    RuleOperator.inLast,
    RuleOperator.notInLast,
    RuleOperator.isEmpty,
    RuleOperator.isNotEmpty,
  },
};

@immutable
class RuleRef {
  const RuleRef({required this.id, required this.name});

  factory RuleRef.fromJson(Map<String, dynamic> json) =>
      RuleRef(id: json['id'] as String, name: json['name'] as String);

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  bool operator ==(Object other) =>
      other is RuleRef && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

@immutable
class RulePeriod {
  const RulePeriod(this.amount, this.unit);

  static const month = RulePeriod(30, PeriodUnit.days);

  factory RulePeriod.fromJson(Map<String, dynamic> json) => RulePeriod(
    json['amount'] as int,
    _byName(PeriodUnit.values, json['unit']),
  );

  final int amount;
  final PeriodUnit unit;

  DateTime startBefore(DateTime now) {
    final utc = now.toUtc();
    return switch (unit) {
      PeriodUnit.days => utc.subtract(Duration(days: amount)),
      PeriodUnit.weeks => utc.subtract(Duration(days: amount * 7)),
      PeriodUnit.months => _monthsBefore(utc, amount),
    };
  }

  Map<String, dynamic> toJson() => {'amount': amount, 'unit': unit.name};

  @override
  bool operator ==(Object other) =>
      other is RulePeriod && other.amount == amount && other.unit == unit;

  @override
  int get hashCode => Object.hash(amount, unit);
}

sealed class RuleNode {
  const RuleNode();

  factory RuleNode.fromJson(Map<String, dynamic> json) =>
      json.containsKey('rules')
      ? RuleGroup.fromJson(json)
      : SmartRule.fromJson(json);

  Map<String, dynamic> toJson();
}

class SmartRule extends RuleNode {
  const SmartRule({
    required this.field,
    required this.operator,
    this.text,
    this.refs = const [],
    this.number,
    this.upper,
    this.period,
  });

  factory SmartRule.fromJson(Map<String, dynamic> json) => SmartRule(
    field: _byName(SmartField.values, json['field']),
    operator: _byName(RuleOperator.values, json['op']),
    text: json['text'] as String?,
    refs: [
      for (final ref in json['refs'] as List<dynamic>? ?? const [])
        RuleRef.fromJson(ref as Map<String, dynamic>),
    ],
    number: json['number'] as num?,
    upper: json['upper'] as num?,
    period: json['period'] == null
        ? null
        : RulePeriod.fromJson(json['period'] as Map<String, dynamic>),
  );

  factory SmartRule.initial(SmartField field) => switch (field) {
    SmartField.title => SmartRule(
      field: field,
      operator: RuleOperator.contains,
    ),
    SmartField.artist ||
    SmartField.albumArtist ||
    SmartField.album ||
    SmartField.genre ||
    SmartField.codec ||
    SmartField.playlist => SmartRule(
      field: field,
      operator: RuleOperator.isAnyOf,
    ),
    SmartField.year => SmartRule(
      field: field,
      operator: RuleOperator.between,
    ),
    SmartField.duration => SmartRule(
      field: field,
      operator: RuleOperator.lessThan,
    ),
    SmartField.rating ||
    SmartField.albumRating ||
    SmartField.artistRating => SmartRule(
      field: field,
      operator: RuleOperator.greaterThan,
      number: 3,
    ),
    SmartField.playCount => SmartRule(
      field: field,
      operator: RuleOperator.greaterThan,
      number: 0,
    ),
    SmartField.recentPlays => SmartRule(
      field: field,
      operator: RuleOperator.greaterThan,
      number: 0,
      period: RulePeriod.month,
    ),
    SmartField.favourite => SmartRule(
      field: field,
      operator: RuleOperator.isTrue,
    ),
    SmartField.lastPlayed || SmartField.dateAdded => SmartRule(
      field: field,
      operator: RuleOperator.inLast,
      period: RulePeriod.month,
    ),
  };

  final SmartField field;
  final RuleOperator operator;
  final String? text;
  final List<RuleRef> refs;
  final num? number;
  final num? upper;
  final RulePeriod? period;

  bool get isValid {
    if (!operatorsFor(field).contains(operator)) return false;
    if (field == SmartField.recentPlays && !_validPeriod(period)) return false;
    return switch (operator) {
      RuleOperator.isAnyOf || RuleOperator.isNoneOf => refs.isNotEmpty,
      RuleOperator.contains || RuleOperator.notContains => _hasText,
      RuleOperator.equals when usesText => _hasText,
      RuleOperator.equals ||
      RuleOperator.greaterThan ||
      RuleOperator.lessThan => number != null,
      RuleOperator.between => switch ((number, upper)) {
        (final low?, final high?) => low <= high,
        _ => false,
      },
      RuleOperator.inLast || RuleOperator.notInLast => _validPeriod(period),
      RuleOperator.isEmpty ||
      RuleOperator.isNotEmpty ||
      RuleOperator.isTrue ||
      RuleOperator.isFalse => true,
    };
  }

  bool get _hasText => text?.trim().isNotEmpty ?? false;

  bool get usesRefs =>
      operator == RuleOperator.isAnyOf || operator == RuleOperator.isNoneOf;

  bool get usesText =>
      operator == RuleOperator.contains ||
      operator == RuleOperator.notContains ||
      (operator == RuleOperator.equals && field == SmartField.title);

  SmartRule withOperator(RuleOperator next) {
    final changed = SmartRule(field: field, operator: next);
    return SmartRule(
      field: field,
      operator: next,
      text: changed.usesText ? text : null,
      refs: changed.usesRefs ? refs : const [],
      number: number,
      upper: next == RuleOperator.between ? upper : null,
      period: period,
    );
  }

  SmartRule copyWith({
    String? Function()? text,
    List<RuleRef>? refs,
    num? Function()? number,
    num? Function()? upper,
    RulePeriod? Function()? period,
  }) => SmartRule(
    field: field,
    operator: operator,
    text: text == null ? this.text : text(),
    refs: refs ?? this.refs,
    number: number == null ? this.number : number(),
    upper: upper == null ? this.upper : upper(),
    period: period == null ? this.period : period(),
  );

  @override
  Map<String, dynamic> toJson() => {
    'field': field.name,
    'op': operator.name,
    if (text != null) 'text': text,
    if (refs.isNotEmpty) 'refs': [for (final ref in refs) ref.toJson()],
    if (number != null) 'number': number,
    if (upper != null) 'upper': upper,
    if (period != null) 'period': period!.toJson(),
  };
}

class RuleGroup extends RuleNode {
  const RuleGroup({this.match = RuleMatch.all, this.children = const []});

  factory RuleGroup.fromJson(Map<String, dynamic> json) => RuleGroup(
    match: _byName(RuleMatch.values, json['match']),
    children: [
      for (final child in json['rules'] as List<dynamic>)
        RuleNode.fromJson(child as Map<String, dynamic>),
    ],
  );

  final RuleMatch match;
  final List<RuleNode> children;

  RuleGroup copyWith({RuleMatch? match, List<RuleNode>? children}) => RuleGroup(
    match: match ?? this.match,
    children: children ?? this.children,
  );

  Iterable<SmartRule> get allRules sync* {
    for (final child in children) {
      switch (child) {
        case SmartRule():
          yield child;
        case RuleGroup():
          yield* child.allRules;
      }
    }
  }

  @override
  Map<String, dynamic> toJson() => {
    'match': match.name,
    'rules': [for (final child in children) child.toJson()],
  };
}

class SmartSort {
  const SmartSort(this.field, {this.descending = false, this.window});

  factory SmartSort.fromJson(Map<String, dynamic> json) => SmartSort(
    _byName(SmartSortField.values, json['field']),
    descending: json['desc'] as bool? ?? false,
    window: json['window'] == null
        ? null
        : RulePeriod.fromJson(json['window'] as Map<String, dynamic>),
  );

  static const random = SmartSort(SmartSortField.random);

  final SmartSortField field;
  final bool descending;
  final RulePeriod? window;

  Map<String, dynamic> toJson() => {
    'field': field.name,
    if (descending) 'desc': true,
    if (window != null) 'window': window!.toJson(),
  };
}

class SmartRules {
  const SmartRules({
    this.root = const RuleGroup(),
    this.sort = SmartSort.random,
    this.maxSongs,
    this.maxMinutes,
    this.maxPerArtist,
  });

  factory SmartRules.fromJson(Map<String, dynamic> json) {
    final version = json['v'];
    if (version is! int || version > currentVersion) {
      throw FormatException('Unsupported smart playlist version: $version');
    }
    return SmartRules(
      root: RuleGroup.fromJson(json['root'] as Map<String, dynamic>),
      sort: json['sort'] == null
          ? SmartSort.random
          : SmartSort.fromJson(json['sort'] as Map<String, dynamic>),
      maxSongs: json['maxSongs'] as int?,
      maxMinutes: json['maxMinutes'] as int?,
      maxPerArtist: json['maxPerArtist'] as int?,
    );
  }

  static const currentVersion = 1;

  final RuleGroup root;
  final SmartSort sort;

  SmartRules copyWith({
    RuleGroup? root,
    SmartSort? sort,
    int? Function()? maxSongs,
    int? Function()? maxMinutes,
    int? Function()? maxPerArtist,
  }) => SmartRules(
    root: root ?? this.root,
    sort: sort ?? this.sort,
    maxSongs: maxSongs == null ? this.maxSongs : maxSongs(),
    maxMinutes: maxMinutes == null ? this.maxMinutes : maxMinutes(),
    maxPerArtist: maxPerArtist == null ? this.maxPerArtist : maxPerArtist(),
  );
  final int? maxSongs;
  final int? maxMinutes;
  final int? maxPerArtist;

  bool get isValid =>
      root.allRules.every((rule) => rule.isValid) &&
      [
        maxSongs,
        maxMinutes,
        maxPerArtist,
      ].every((limit) => limit == null || limit > 0) &&
      (sort.window == null || _validPeriod(sort.window));

  Set<RulePeriod> get playWindows => {
    for (final rule in root.allRules)
      if (rule.field == SmartField.recentPlays && rule.period != null)
        rule.period!,
    if (sort.field == SmartSortField.recentPlays)
      sort.window ?? RulePeriod.month,
  };

  Set<RatedSet> get ratedSets => {
    for (final rule in root.allRules) ?ratedSetOf(rule.field),
  };

  Set<String> get playlistIds => {
    for (final rule in root.allRules)
      if (rule.field == SmartField.playlist)
        for (final ref in rule.refs) ref.id,
  };

  Map<String, dynamic> toJson() => {
    'v': currentVersion,
    'root': root.toJson(),
    'sort': sort.toJson(),
    if (maxSongs != null) 'maxSongs': maxSongs,
    if (maxMinutes != null) 'maxMinutes': maxMinutes,
    if (maxPerArtist != null) 'maxPerArtist': maxPerArtist,
  };
}

DateTime _monthsBefore(DateTime utc, int months) {
  final firstOfTarget = DateTime.utc(utc.year, utc.month - months);
  final lastDay = DateTime.utc(
    firstOfTarget.year,
    firstOfTarget.month + 1,
    0,
  ).day;
  return DateTime.utc(
    firstOfTarget.year,
    firstOfTarget.month,
    utc.day > lastDay ? lastDay : utc.day,
    utc.hour,
    utc.minute,
    utc.second,
  );
}

bool _validPeriod(RulePeriod? period) => period != null && period.amount > 0;

T _byName<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  throw FormatException('Unknown $T: $name');
}
