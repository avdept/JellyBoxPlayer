import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/home_provider.dart';

class HomeAutoRefresh extends ConsumerStatefulWidget {
  const HomeAutoRefresh({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HomeAutoRefresh> createState() => _HomeAutoRefreshState();
}

class _HomeAutoRefreshState extends ConsumerState<HomeAutoRefresh> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    ref.listenManual(contentUpdateIntervalProvider, (_, interval) {
      _timer?.cancel();
      final duration = interval.duration;
      _timer = duration == null
          ? null
          : Timer.periodic(
              duration,
              (_) => ref.read(homeActionsProvider).refreshSectionsIfOnline(),
            );
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
