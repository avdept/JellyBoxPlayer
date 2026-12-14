import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/providers/app_settings_provider.dart';
import 'package:jplayer/src/domain/providers/saved_renderers_provider.dart';

class UpnpDiscoveryState {
  const UpnpDiscoveryState({this.renderers = const [], this.scanning = false});

  final List<UpnpRenderer> renderers;
  final bool scanning;
}

class UpnpRenderersNotifier extends StateNotifier<UpnpDiscoveryState> {
  UpnpRenderersNotifier(
    this._controlPoint, {
    Future<List<UpnpRenderer>> Function()? saved,
  }) : _saved = saved,
       super(const UpnpDiscoveryState());

  final UpnpControlPoint _controlPoint;
  final Future<List<UpnpRenderer>> Function()? _saved;
  StreamSubscription<UpnpRenderer>? _subscription;
  var _generation = 0;

  Future<void> refresh({
    Duration timeout = const Duration(seconds: 4),
  }) async {
    final generation = ++_generation;
    await _subscription?.cancel();
    if (!mounted) return;

    final found = <String, UpnpRenderer>{
      for (final renderer in state.renderers) renderer.id: renderer,
    };
    state = UpnpDiscoveryState(renderers: state.renderers, scanning: true);

    final done = Completer<void>();
    void finish() {
      if (done.isCompleted) return;
      done.complete();
    }

    final saved = _reachSaved(found, generation);

    _subscription = _controlPoint
        .discoverRenderers(timeout: timeout)
        .listen(
          (renderer) {
            found[renderer.id] = renderer;
            if (!mounted) return;
            state = UpnpDiscoveryState(
              renderers: _sorted(found.values),
              scanning: true,
            );
          },
          onDone: finish,
          onError: (Object _) => finish(),
          cancelOnError: true,
        );

    await Future.wait([done.future, saved]);
    if (mounted && generation == _generation) {
      state = UpnpDiscoveryState(renderers: _sorted(found.values));
    }
  }

  Future<void> _reachSaved(
    Map<String, UpnpRenderer> found,
    int generation,
  ) async {
    final reach = _saved;
    if (reach == null) return;
    try {
      for (final renderer in await reach()) {
        found.putIfAbsent(renderer.id, () => renderer);
      }
    } on Object {
      return;
    }
    if (!mounted || generation != _generation) return;
    state = UpnpDiscoveryState(
      renderers: _sorted(found.values),
      scanning: true,
    );
  }

  void adopt(UpnpRenderer renderer) {
    if (!mounted || state.renderers.any((known) => known.id == renderer.id)) {
      return;
    }
    state = UpnpDiscoveryState(
      renderers: _sorted([...state.renderers, renderer]),
      scanning: state.scanning,
    );
  }

  void forget(String id) {
    if (!mounted) return;
    state = UpnpDiscoveryState(
      renderers: [...state.renderers.where((renderer) => renderer.id != id)],
      scanning: state.scanning,
    );
  }

  List<UpnpRenderer> _sorted(Iterable<UpnpRenderer> renderers) =>
      renderers.toList()..sort((a, b) {
        final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
        return byName != 0 ? byName : a.host.compareTo(b.host);
      });

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

final upnpControlPointProvider = Provider<UpnpControlPoint>(
  (ref) => UpnpControlPoint(),
);

final upnpRenderersProvider =
    StateNotifierProvider<UpnpRenderersNotifier, UpnpDiscoveryState>(
      (ref) {
        final controlPoint = ref.watch(upnpControlPointProvider);
        return UpnpRenderersNotifier(
          controlPoint,
          saved: () async =>
              ref.read(settingProvider(AppSetting.manualDlnaDevices))
              ? ref.read(savedRenderersProvider.notifier).reach(controlPoint)
              : const <UpnpRenderer>[],
        );
      },
    );
