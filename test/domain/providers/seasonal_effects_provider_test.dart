import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../provider_container.dart';

void main() {
  Set<SeasonalEffect> effectsOn(int year, int month, int day) =>
      SeasonalEffects.on(DateTime(year, month, day, 15)).effects;

  group('SeasonalEffects.on', () {
    test('- nothing outside the season', () {
      expect(effectsOn(2026, 11, 30), isEmpty);
      expect(effectsOn(2027, 1, 8), isEmpty);
      expect(effectsOn(2026, 7, 1), isEmpty);
    });

    test('- snow and the snowman from 1 December to 7 January', () {
      for (final day in [
        (2026, 12, 1),
        (2026, 12, 31),
        (2027, 1, 1),
        (2027, 1, 7),
      ]) {
        expect(
          effectsOn(day.$1, day.$2, day.$3),
          containsAll([SeasonalEffect.snowfall, SeasonalEffect.snowman]),
        );
      }
    });

    test('- Santa hat from 1 to 26 December', () {
      expect(effectsOn(2026, 12, 1), contains(SeasonalEffect.santaHat));
      expect(effectsOn(2026, 12, 26), contains(SeasonalEffect.santaHat));
      expect(effectsOn(2026, 12, 27), isNot(contains(SeasonalEffect.santaHat)));
    });

    test('- greetings only on 24 and 31 December', () {
      final occasions = {
        for (var day = 20; day <= 31; day++)
          day: SeasonalEffects.on(DateTime(2026, 12, day)).occasion,
      }..removeWhere((_, occasion) => occasion == null);
      expect(occasions, {
        24: SeasonalOccasion.christmasEve,
        31: SeasonalOccasion.newYearsEve,
      });
      expect(SeasonalEffects.on(DateTime(2027)).occasion, isNull);
    });

    test('- confetti only on 1 January', () {
      expect(effectsOn(2027, 1, 1), contains(SeasonalEffect.confetti));
      expect(effectsOn(2026, 12, 31), isNot(contains(SeasonalEffect.confetti)));
      expect(effectsOn(2027, 1, 2), isNot(contains(SeasonalEffect.confetti)));
    });

    test('- uses the local calendar day, not the time of day', () {
      expect(
        SeasonalEffects.on(DateTime(2026, 12, 24, 23, 59)).occasion,
        SeasonalOccasion.christmasEve,
      );
      expect(
        SeasonalEffects.on(DateTime(2026, 12, 25, 0, 1)).occasion,
        isNull,
      );
    });
  });

  group('seasonal providers', () {
    late DateTime now;

    Future<ProviderContainer> containerAt(
      DateTime date, [
      Map<String, Object> prefs = const {},
    ]) async {
      now = date;
      SharedPreferences.setMockInitialValues(prefs);
      final instance = await SharedPreferences.getInstance();
      final container = createProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) => instance),
          seasonalClockProvider.overrideWithValue(() => now),
        ],
      );
      await container.read(sharedPreferencesProvider.future);
      return container;
    }

    test('- the setting turns every effect off', () async {
      final container = await containerAt(DateTime(2026, 12, 25));
      expect(container.read(seasonalEffectsProvider).effects, isNotEmpty);

      container
          .read(appSettingsProvider.notifier)
          .setEnabled(AppSetting.seasonalEffects, value: false);

      expect(container.read(seasonalEffectsProvider).effects, isEmpty);
      expect(container.read(seasonalGreetingProvider), isNull);
    });

    test(
      '- a dismissed greeting stays hidden for that occasion only',
      () async {
        final container = await containerAt(DateTime(2026, 12, 24));
        expect(
          container.read(seasonalGreetingProvider),
          SeasonalOccasion.christmasEve,
        );

        dismissSeasonalGreeting(container.read);
        expect(container.read(seasonalGreetingProvider), isNull);

        now = DateTime(2026, 12, 31);
        container.invalidate(seasonalEffectsProvider);
        expect(
          container.read(seasonalGreetingProvider),
          SeasonalOccasion.newYearsEve,
        );
      },
    );

    test('- dismissing last year does not hide this year', () async {
      final container = await containerAt(DateTime(2025, 12, 24));
      dismissSeasonalGreeting(container.read);

      now = DateTime(2026, 12, 24);
      container.invalidate(seasonalEffectsProvider);
      expect(
        container.read(seasonalGreetingProvider),
        SeasonalOccasion.christmasEve,
      );
    });

    test('- confetti fires once per New Year', () async {
      final container = await containerAt(DateTime(2027));
      expect(claimSeasonalConfetti(container.read), isTrue);
      expect(claimSeasonalConfetti(container.read), isFalse);

      now = DateTime(2028);
      container.invalidate(seasonalEffectsProvider);
      expect(claimSeasonalConfetti(container.read), isTrue);
    });

    test(
      '- the setting is offered all season, even after turning it off',
      () async {
        final container = await containerAt(DateTime(2026, 12));
        container
            .read(appSettingsProvider.notifier)
            .setEnabled(AppSetting.seasonalEffects, value: false);
        expect(container.read(holidaySeasonProvider), isTrue);

        for (final (date, offered) in [
          (DateTime(2026, 11, 30), false),
          (DateTime(2027, 1, 7), true),
          (DateTime(2027, 1, 8), false),
        ]) {
          now = date;
          container.invalidate(holidaySeasonProvider);
          expect(
            container.read(holidaySeasonProvider),
            offered,
            reason: '$date',
          );
        }
      },
    );

    test('- no confetti on other days', () async {
      final container = await containerAt(DateTime(2026, 12, 31));
      expect(claimSeasonalConfetti(container.read), isFalse);
    });
  });
}
