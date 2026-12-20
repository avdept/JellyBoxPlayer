import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

String smartFieldLabel(SmartField field, {bool linked = false}) =>
    switch (field) {
      SmartField.title => S.current.title,
      SmartField.artist => S.current.artist,
      SmartField.albumArtist => S.current.albumArtistField,
      SmartField.album => S.current.album,
      SmartField.genre => S.current.genre,
      SmartField.year => S.current.year,
      SmartField.duration => S.current.length,
      SmartField.codec => S.current.format,
      SmartField.favourite => S.current.liked,
      SmartField.rating => S.current.rating,
      SmartField.albumRating => S.current.albumRating,
      SmartField.artistRating => S.current.artistRating,
      SmartField.playCount => S.current.playCount,
      SmartField.lastPlayed => S.current.lastPlayed,
      SmartField.dateAdded => S.current.dateAddedField,
      SmartField.playlist => S.current.playlist,
      SmartField.recentPlays => _recentPlaysLabel(linked: linked),
    };

String ratingOfLabel(SmartField field) => switch (field) {
  SmartField.albumRating => S.current.ratingOfAlbum,
  SmartField.artistRating => S.current.ratingOfArtist,
  _ => S.current.ratingOfSong,
};

String _recentPlaysLabel({required bool linked}) =>
    linked ? S.current.playsInJellybox : S.current.playsOnThisDevice;

String smartOperatorLabel(SmartField field, RuleOperator operator) => switch ((
  field,
  operator,
)) {
  (SmartField.favourite, RuleOperator.isTrue) => S.current.ruleIsLiked,
  (SmartField.favourite, _) => S.current.ruleIsNotLiked,
  (SmartField.playlist, RuleOperator.isAnyOf) => S.current.ruleIsIn,
  (SmartField.playlist, _) => S.current.ruleIsNotIn,
  (SmartField.lastPlayed, RuleOperator.inLast) => S.current.ruleInTheLast,
  (SmartField.lastPlayed, RuleOperator.notInLast) => S.current.ruleNotInTheLast,
  (SmartField.lastPlayed, RuleOperator.isEmpty) => S.current.ruleNever,
  (SmartField.lastPlayed, RuleOperator.isNotEmpty) => S.current.ruleEver,
  (SmartField.dateAdded, RuleOperator.inLast) => S.current.ruleInTheLast,
  (SmartField.dateAdded, RuleOperator.notInLast) => S.current.ruleBeforeTheLast,
  (SmartField.duration, RuleOperator.greaterThan) => S.current.ruleLongerThan,
  (SmartField.duration, RuleOperator.lessThan) => S.current.ruleShorterThan,
  (_, RuleOperator.isAnyOf) => S.current.ruleIs,
  (_, RuleOperator.isNoneOf) => S.current.ruleIsNot,
  (_, RuleOperator.equals) => S.current.ruleIs,
  (_, RuleOperator.contains) => S.current.ruleContains,
  (_, RuleOperator.notContains) => S.current.ruleDoesNotContain,
  (_, RuleOperator.greaterThan) => S.current.ruleMoreThan,
  (_, RuleOperator.lessThan) => S.current.ruleLessThan,
  (_, RuleOperator.between) => S.current.ruleBetween,
  (_, RuleOperator.inLast) => S.current.ruleInTheLast,
  (_, RuleOperator.notInLast) => S.current.ruleNotInTheLast,
  (_, RuleOperator.isEmpty) => S.current.ruleIsEmpty,
  (_, RuleOperator.isNotEmpty) => S.current.ruleIsSet,
  (_, RuleOperator.isTrue) => S.current.ruleYes,
  (_, RuleOperator.isFalse) => S.current.ruleNo,
};

String periodUnitLabel(PeriodUnit unit) => switch (unit) {
  PeriodUnit.days => S.current.periodDays,
  PeriodUnit.weeks => S.current.periodWeeks,
  PeriodUnit.months => S.current.periodMonths,
};

String smartSortLabel(SmartSortField field, {bool linked = false}) =>
    switch (field) {
      SmartSortField.random => S.current.random,
      SmartSortField.title => S.current.title,
      SmartSortField.artist => S.current.artist,
      SmartSortField.album => S.current.album,
      SmartSortField.year => S.current.year,
      SmartSortField.duration => S.current.length,
      SmartSortField.playCount => S.current.playCount,
      SmartSortField.lastPlayed => S.current.lastPlayed,
      SmartSortField.dateAdded => S.current.dateAddedField,
      SmartSortField.rating => S.current.rating,
      SmartSortField.recentPlays => _recentPlaysLabel(linked: linked),
    };

String smartRefreshLabel(SmartRefresh refresh) => switch (refresh) {
  SmartRefresh.live => S.current.refreshOnOpening,
  SmartRefresh.daily => S.current.refreshDaily,
  SmartRefresh.weekly => S.current.refreshWeekly,
  SmartRefresh.manual => S.current.refreshManually,
};

String smartUpdatedLabel(DateTime refreshedAt, {required DateTime now}) {
  final age = now.difference(refreshedAt);
  if (age < const Duration(minutes: 1)) return S.current.updatedJustNow;
  if (age < const Duration(hours: 1)) {
    return S.current.minutesAgo(age.inMinutes);
  }
  if (age < const Duration(days: 1)) return S.current.hoursAgo(age.inHours);
  if (age < const Duration(days: 2)) return S.current.updatedYesterday;
  return S.current.daysAgo(age.inDays);
}
