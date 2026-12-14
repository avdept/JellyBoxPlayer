import 'dart:async';

import 'package:jplayer/src/domain/providers/seasonal_effects_provider.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  seasonalClock = () => DateTime(2026, 6, 15, 12);
  await testMain();
}
