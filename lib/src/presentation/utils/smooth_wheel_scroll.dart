import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';

typedef FrameScheduler = void Function(FrameCallback callback);

class SmoothWheelScroll {
  SmoothWheelScroll({required this.dispatch, required this.scheduleFrame});

  static const stiffness = 14.0;
  static const _fallbackFrame = Duration(milliseconds: 16);
  static const _maxFrame = Duration(milliseconds: 50);
  static const _settleDistance = 0.5;
  static const _settleSpeed = 20.0;

  final void Function(PointerEvent event) dispatch;
  final FrameScheduler scheduleFrame;

  PointerScrollEvent? _template;
  Offset _remaining = Offset.zero;
  Offset _velocity = Offset.zero;
  Duration? _lastFrame;
  Duration _elapsed = Duration.zero;
  var _scheduled = false;

  static void install() {
    final binding = GestureBinding.instance;
    final dispatcher = binding.platformDispatcher;
    final original = dispatcher.onPointerDataPacket;
    if (original == null) return;
    final smooth = SmoothWheelScroll(
      dispatch: binding.handlePointerEvent,
      scheduleFrame: (callback) {
        SchedulerBinding.instance
          ..scheduleFrameCallback(callback)
          ..scheduleFrame();
      },
    );
    double? ratioFor(int viewId) =>
        dispatcher.view(id: viewId)?.devicePixelRatio;
    dispatcher.onPointerDataPacket = (packet) {
      final wheel = <ui.PointerData>[];
      final rest = <ui.PointerData>[];
      for (final data in packet.data) {
        (isWheel(data) ? wheel : rest).add(data);
      }
      if (rest.isNotEmpty) original(ui.PointerDataPacket(data: rest));
      for (final event in PointerEventConverter.expand(wheel, ratioFor)) {
        if (event is PointerScrollEvent) smooth.add(event);
      }
    };
  }

  static bool isWheel(ui.PointerData data) =>
      data.signalKind == ui.PointerSignalKind.scroll &&
      data.kind == ui.PointerDeviceKind.mouse;

  bool get isAnimating => _remaining != Offset.zero;

  void add(PointerScrollEvent event) {
    final reversed =
        _remaining.dx * event.scrollDelta.dx < 0 ||
        _remaining.dy * event.scrollDelta.dy < 0;
    if (reversed) {
      _remaining = event.scrollDelta;
      _velocity = Offset.zero;
    } else {
      _remaining += event.scrollDelta;
    }
    _template = event;
    _elapsed = Duration.zero;
    if (!_scheduled && isAnimating) {
      _scheduled = true;
      scheduleFrame(_onFrame);
    }
  }

  void _onFrame(Duration now) {
    _scheduled = false;
    final template = _template;
    if (template == null || !isAnimating) return;
    final last = _lastFrame;
    final frame = last == null
        ? _fallbackFrame
        : Duration(
            microseconds: min(
              (now - last).inMicroseconds,
              _maxFrame.inMicroseconds,
            ),
          );
    _lastFrame = now;
    _elapsed += frame;

    final dt = frame.inMicroseconds / Duration.microsecondsPerSecond;
    final decay = exp(-stiffness * dt);
    final drive = _velocity - _remaining * stiffness;
    final left = (_remaining - drive * dt) * decay;
    _velocity = (_velocity - drive * (stiffness * dt)) * decay;
    var step = _remaining - left;
    if (left.distance < _settleDistance && _velocity.distance < _settleSpeed) {
      step = _remaining;
      _velocity = Offset.zero;
    }
    _remaining -= step;

    dispatch(
      PointerScrollEvent(
        timeStamp: template.timeStamp + _elapsed,
        kind: template.kind,
        device: template.device,
        viewId: template.viewId,
        position: template.position,
        embedderId: template.embedderId,
        scrollDelta: step,
      ),
    );

    if (isAnimating) {
      _scheduled = true;
      scheduleFrame(_onFrame);
    } else {
      _lastFrame = null;
    }
  }
}
