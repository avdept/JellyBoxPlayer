import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/domain/models/models.dart';

String smartFieldLabel(SmartField field, {bool linked = false}) =>
    switch (field) {
      SmartField.title => 'Title',
      SmartField.artist => 'Artist',
      SmartField.albumArtist => 'Album artist',
      SmartField.album => 'Album',
      SmartField.genre => 'Genre',
      SmartField.year => 'Year',
      SmartField.duration => 'Length',
      SmartField.codec => 'Format',
      SmartField.favourite => 'Liked',
      SmartField.rating => 'Rating',
      SmartField.albumRating => 'Album rating',
      SmartField.artistRating => 'Artist rating',
      SmartField.playCount => 'Play count',
      SmartField.lastPlayed => 'Last played',
      SmartField.dateAdded => 'Date added',
      SmartField.playlist => 'Playlist',
      SmartField.recentPlays => _recentPlaysLabel(linked: linked),
    };

String ratingOfLabel(SmartField field) => switch (field) {
  SmartField.albumRating => 'of album',
  SmartField.artistRating => 'of artist',
  _ => 'of song',
};

String _recentPlaysLabel({required bool linked}) =>
    linked ? 'Plays in JellyBox' : 'Plays on this device';

String smartOperatorLabel(SmartField field, RuleOperator operator) =>
    switch ((field, operator)) {
      (SmartField.favourite, RuleOperator.isTrue) => 'is liked',
      (SmartField.favourite, _) => 'is not liked',
      (SmartField.playlist, RuleOperator.isAnyOf) => 'is in',
      (SmartField.playlist, _) => 'is not in',
      (SmartField.lastPlayed, RuleOperator.inLast) => 'in the last',
      (SmartField.lastPlayed, RuleOperator.notInLast) => 'not in the last',
      (SmartField.lastPlayed, RuleOperator.isEmpty) => 'never',
      (SmartField.lastPlayed, RuleOperator.isNotEmpty) => 'ever',
      (SmartField.dateAdded, RuleOperator.inLast) => 'in the last',
      (SmartField.dateAdded, RuleOperator.notInLast) => 'before the last',
      (SmartField.duration, RuleOperator.greaterThan) => 'longer than',
      (SmartField.duration, RuleOperator.lessThan) => 'shorter than',
      (_, RuleOperator.isAnyOf) => 'is',
      (_, RuleOperator.isNoneOf) => 'is not',
      (_, RuleOperator.equals) => 'is',
      (_, RuleOperator.contains) => 'contains',
      (_, RuleOperator.notContains) => "doesn't contain",
      (_, RuleOperator.greaterThan) => 'more than',
      (_, RuleOperator.lessThan) => 'less than',
      (_, RuleOperator.between) => 'between',
      (_, RuleOperator.inLast) => 'in the last',
      (_, RuleOperator.notInLast) => 'not in the last',
      (_, RuleOperator.isEmpty) => 'is empty',
      (_, RuleOperator.isNotEmpty) => 'is set',
      (_, RuleOperator.isTrue) => 'yes',
      (_, RuleOperator.isFalse) => 'no',
    };

String periodUnitLabel(PeriodUnit unit) => switch (unit) {
  PeriodUnit.days => 'days',
  PeriodUnit.weeks => 'weeks',
  PeriodUnit.months => 'months',
};

String smartSortLabel(SmartSortField field, {bool linked = false}) =>
    switch (field) {
      SmartSortField.random => 'Random',
      SmartSortField.title => 'Title',
      SmartSortField.artist => 'Artist',
      SmartSortField.album => 'Album',
      SmartSortField.year => 'Year',
      SmartSortField.duration => 'Length',
      SmartSortField.playCount => 'Play count',
      SmartSortField.lastPlayed => 'Last played',
      SmartSortField.dateAdded => 'Date added',
      SmartSortField.rating => 'Rating',
      SmartSortField.recentPlays => _recentPlaysLabel(linked: linked),
    };

String smartRefreshLabel(SmartRefresh refresh) => switch (refresh) {
  SmartRefresh.live => 'Every time',
  SmartRefresh.daily => 'Daily',
  SmartRefresh.weekly => 'Weekly',
  SmartRefresh.manual => 'Only when I refresh',
};

String smartUpdatedLabel(DateTime refreshedAt, {required DateTime now}) {
  final age = now.difference(refreshedAt);
  if (age < const Duration(minutes: 1)) return 'just now';
  if (age < const Duration(hours: 1)) return '${age.inMinutes} min ago';
  if (age < const Duration(days: 1)) return '${age.inHours} h ago';
  if (age < const Duration(days: 2)) return 'yesterday';
  return '${age.inDays} days ago';
}
