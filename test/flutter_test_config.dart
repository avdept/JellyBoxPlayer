import 'dart:async';
import 'dart:ui';

import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  seasonalClock = () => DateTime(2026, 6, 15, 12);
  await S.load(const Locale('en'));
  await testMain();
}
