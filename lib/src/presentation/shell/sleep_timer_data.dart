import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/sleep_timer_provider.dart';

mixin SleepTimerData<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  late SleepTimerMode sleepMode;
  late int sleepTracks;
  late int sleepMinutes;
  late ({int hour, int minute}) sleepTime;

  bool get sleepTimerRunning => ref.watch(sleepTimerProvider) != null;

  @override
  void initState() {
    super.initState();
    final timer = ref.read(sleepTimerProvider);
    final last = SleepTimerSelection.parse(
      ref.read(appSettingsProvider.notifier).valueOf(AppSetting.sleepTimerLast),
    );
    sleepMode = timer?.mode ?? last.mode ?? SleepTimerMode.minutes;
    sleepTracks = timer?.tracks ?? last.tracks ?? 5;
    sleepMinutes = timer?.minutes ?? last.minutes ?? 15;
    final inAnHour = DateTime.now().add(const Duration(hours: 1));
    final endsAt = timer?.mode == SleepTimerMode.time ? timer!.endsAt! : null;
    sleepTime = endsAt != null
        ? (hour: endsAt.hour, minute: endsAt.minute)
        : last.hour != null
        ? (hour: last.hour!, minute: last.minute!)
        : (hour: inAnHour.hour, minute: inAnHour.minute);
  }

  bool canStartSleepTimer({required int? tracks}) =>
      sleepMode != SleepTimerMode.tracks || (tracks ?? 0) > 0;

  bool startSleepTimer({required int? tracks}) {
    final notifier = ref.read(sleepTimerProvider.notifier);
    switch (sleepMode) {
      case SleepTimerMode.tracks:
        if (tracks == null || tracks < 1) return false;
        notifier.startTracks(tracks);
      case SleepTimerMode.minutes:
        notifier.startMinutes(sleepMinutes);
      case SleepTimerMode.time:
        notifier.startTime(sleepTime.hour, sleepTime.minute);
    }
    return true;
  }

  void stopSleepTimer() {
    if (ref.read(sleepTimerProvider) != null) {
      ref.read(sleepTimerProvider.notifier).cancel();
    }
  }
}
