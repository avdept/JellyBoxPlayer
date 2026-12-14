import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/current_day_provider.dart';

enum SeasonalEffect { snowfall, santaHat, snowman, greeting, confetti }

enum SeasonalOccasion { christmasEve, newYearsEve }

@immutable
class SeasonalEffects {
  const SeasonalEffects({
    required this.date,
    this.effects = const {},
    this.occasion,
  });

  factory SeasonalEffects.on(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final occasion = seasonalOccasionOn(day);
    final season = isHolidaySeason(day);
    final newYear = day.month == 1 && day.day == 1;
    return SeasonalEffects(
      date: day,
      occasion: occasion,
      effects: {
        if (season) ...[
          SeasonalEffect.snowfall,
          SeasonalEffect.snowman,
        ],
        if (day.month == 12 && day.day <= 26) SeasonalEffect.santaHat,
        if (occasion != null) SeasonalEffect.greeting,
        if (newYear) SeasonalEffect.confetti,
      },
    );
  }

  final DateTime date;
  final Set<SeasonalEffect> effects;
  final SeasonalOccasion? occasion;

  bool has(SeasonalEffect effect) => effects.contains(effect);

  String? get occasionKey => switch (occasion) {
    final occasion? => '${occasion.name}-${date.year}',
    null => null,
  };

  @override
  bool operator ==(Object other) =>
      other is SeasonalEffects &&
      other.date == date &&
      other.occasion == occasion &&
      other.effects.length == effects.length &&
      other.effects.containsAll(effects);

  @override
  int get hashCode =>
      Object.hash(date, occasion, Object.hashAllUnordered(effects));
}

bool isHolidaySeason(DateTime date) =>
    date.month == 12 || (date.month == 1 && date.day <= 7);

SeasonalOccasion? seasonalOccasionOn(DateTime date) =>
    switch ((date.month, date.day)) {
      (12, 24) => SeasonalOccasion.christmasEve,
      (12, 31) => SeasonalOccasion.newYearsEve,
      _ => null,
    };

@visibleForTesting
DateTime Function() seasonalClock = DateTime.now;

final seasonalClockProvider = Provider<DateTime Function()>(
  (ref) => seasonalClock,
);

final seasonalEffectsProvider = Provider<SeasonalEffects>((ref) {
  ref.watch(currentDayProvider);
  final now = ref.watch(seasonalClockProvider)();
  if (!ref.watch(settingProvider(AppSetting.seasonalEffects))) {
    return SeasonalEffects(date: DateTime(now.year, now.month, now.day));
  }
  final today = SeasonalEffects.on(now);
  final midnight = DateTime(now.year, now.month, now.day + 1);
  final tomorrow = SeasonalEffects.on(midnight);
  if (tomorrow.effects.isNotEmpty || today.effects.isNotEmpty) {
    final timer = Timer(midnight.difference(now), ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return today;
});

final holidaySeasonProvider = Provider<bool>((ref) {
  ref.watch(currentDayProvider);
  return isHolidaySeason(ref.watch(seasonalClockProvider)());
});

final ProviderFamily<bool, SeasonalEffect> seasonalEffectProvider =
    Provider.family<bool, SeasonalEffect>(
      (ref, effect) => ref.watch(seasonalEffectsProvider).has(effect),
    );

final seasonalGreetingProvider = Provider<SeasonalOccasion?>((ref) {
  final seasonal = ref.watch(seasonalEffectsProvider);
  final key = seasonal.occasionKey;
  if (key == null || !seasonal.has(SeasonalEffect.greeting)) return null;
  final dismissed = ref.watch(
    appSettingsProvider.select(
      (settings) => settings[AppSetting.seasonalGreetingDismissed],
    ),
  );
  return dismissed == key ? null : seasonal.occasion;
});

typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

void dismissSeasonalGreeting(ProviderReader read) {
  final key = read(seasonalEffectsProvider).occasionKey;
  if (key == null) return;
  read(
    appSettingsProvider.notifier,
  ).setValue(AppSetting.seasonalGreetingDismissed, key);
}

bool claimSeasonalConfetti(ProviderReader read) {
  final seasonal = read(seasonalEffectsProvider);
  if (!seasonal.has(SeasonalEffect.confetti)) return false;
  final key = 'newYear-${seasonal.date.year}';
  final settings = read(appSettingsProvider.notifier);
  if (settings.valueOf(AppSetting.seasonalConfettiShown) == key) return false;
  settings.setValue(AppSetting.seasonalConfettiShown, key);
  return true;
}
