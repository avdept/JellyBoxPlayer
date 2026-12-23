import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/playlist_cover/playlist_cover_design.dart';
import 'package:jplayer/src/core/smart_playlists/smart_rules.dart';
import 'package:jplayer/src/presentation/shell/playlist_cover_editing.dart';
import 'package:jplayer/src/presentation/shell/smart_rule_editing.dart';

void main() {
  group('rule fields', () {
    const fields = [
      SmartField.title,
      SmartField.rating,
      SmartField.albumRating,
      SmartField.genre,
    ];

    test('the three rating fields are offered as one "rating" choice', () {
      final rule = SmartRule.initial(SmartField.albumRating);

      expect(shownRuleField(rule), SmartField.rating);
      expect(ruleFieldChoices(fields, rule), [
        SmartField.title,
        SmartField.rating,
        SmartField.genre,
      ]);
      expect(ruleRatingTargets(fields, rule), [
        SmartField.rating,
        SmartField.albumRating,
      ]);
    });

    test('a field the server no longer offers stays selectable', () {
      final rule = SmartRule.initial(SmartField.artistRating);

      expect(
        ruleRatingTargets(fields, rule),
        contains(SmartField.artistRating),
      );
      expect(
        ruleFieldChoices(const [SmartField.title], rule),
        contains(SmartField.rating),
      );
    });

    test('a rule that is not about ratings has no rating target', () {
      expect(
        ruleRatingTargets(fields, SmartRule.initial(SmartField.genre)),
        isNull,
      );
    });

    test('switching the rated thing keeps the number', () {
      const rule = SmartRule(
        field: SmartField.rating,
        operator: RuleOperator.between,
        number: 2,
        upper: 4,
      );

      final next = ruleRatedOf(rule, SmartField.albumRating);

      expect(next.field, SmartField.albumRating);
      expect(next.operator, RuleOperator.between);
      expect((next.number, next.upper), (2, 4));
    });
  });

  group('rule values', () {
    test('each operator asks for the right kind of value', () {
      RuleValueKind kind(SmartField field, RuleOperator operator) =>
          ruleValueKind(SmartRule(field: field, operator: operator));

      expect(
        kind(SmartField.genre, RuleOperator.isAnyOf),
        RuleValueKind.refs,
      );
      expect(kind(SmartField.title, RuleOperator.equals), RuleValueKind.text);
      expect(
        kind(SmartField.year, RuleOperator.equals),
        RuleValueKind.number,
      );
      expect(kind(SmartField.year, RuleOperator.between), RuleValueKind.range);
      expect(
        kind(SmartField.dateAdded, RuleOperator.inLast),
        RuleValueKind.period,
      );
      expect(
        kind(SmartField.favourite, RuleOperator.isTrue),
        RuleValueKind.none,
      );
    });

    test('only a recent plays count asks for a time window', () {
      expect(
        ruleCountsRecentPlays(SmartRule.initial(SmartField.recentPlays)),
        isTrue,
      );
      expect(
        ruleCountsRecentPlays(SmartRule.initial(SmartField.playCount)),
        isFalse,
      );
    });

    test('length is typed in minutes and stored in seconds', () {
      final rule = SmartRule.initial(SmartField.duration);

      expect(parseRuleNumber(rule, '2.5'), 150);
      expect(ruleNumberText(rule, 150), '2.5');
      expect(ruleNumberText(rule, 180), '3');
      expect(parseRuleNumber(rule, ''), isNull);
      expect(ruleNumberText(rule, null), '');
    });

    test('other numbers are stored as typed', () {
      final rule = SmartRule.initial(SmartField.year);

      expect(parseRuleNumber(rule, '1994'), 1994);
      expect(ruleNumberText(rule, 1994), '1994');
    });
  });

  group('cover colours from artwork', () {
    const dark = Color(0xFF101010);
    const red = Color(0xFFE00000);
    const blue = Color(0xFF0000E0);

    test('skips the background and repeated colours', () {
      final palette = coverPaletteFrom(
        background: dark,
        candidates: [dark, red, null, red, blue],
      );

      expect(palette?.shapes, [red, blue]);
      expect(palette?.text, const Color(0xFFFFFFFF));
    });

    test('uses dark text on a light background', () {
      final palette = coverPaletteFrom(
        background: const Color(0xFFF5F5F5),
        candidates: [red],
      );

      expect(palette?.text, const Color(0xFF151515));
    });

    test('gives nothing without a background or a second colour', () {
      expect(coverPaletteFrom(background: null, candidates: [red]), isNull);
      expect(coverPaletteFrom(background: dark, candidates: [dark]), isNull);
    });

    test('title size snaps to tenths inside the allowed range', () {
      expect(snapCoverTitleScale(1.04), 1.0);
      expect(snapCoverTitleScale(1.26), 1.3);
      expect(snapCoverTitleScale(5), coverTitleScaleMax);
      expect(snapCoverTitleScale(0), coverTitleScaleMin);
    });
  });
}
