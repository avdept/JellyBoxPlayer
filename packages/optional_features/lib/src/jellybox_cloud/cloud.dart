import 'dart:async';

import 'package:optional_features/src/jellybox_cloud/host.dart';
import 'package:optional_features/src/jellybox_cloud/models.dart';
import 'package:meta/meta.dart';

@immutable
class RemoteSession {
  const RemoteSession({
    required this.doc,
    required this.ageMs,
    required this.receivedAt,
  });

  final SessionDoc doc;
  final int ageMs;
  final DateTime receivedAt;

  Duration positionAt(DateTime now) => Duration.zero;
}

@immutable
class CloudState {
  const CloudState({
    this.status = ConductorStatus.off,
    this.devices = const [],
    this.remote,
    this.account,
    this.busy = false,
    this.lastHandoffMs,
    this.error,
    this.handingOffTo,
  });

  final ConductorStatus status;
  final List<ConductorDevice> devices;
  final RemoteSession? remote;
  final ContinuityAccount? account;
  final bool busy;
  final int? lastHandoffMs;
  final String? error;
  final String? handingOffTo;

  bool get signedIn => account != null;

  bool get isConnected =>
      status == ConductorStatus.listening ||
      status == ConductorStatus.rendering;

  List<ConductorDevice> get targets => devices.where((d) => !d.isSelf).toList();

  ConductorDevice? get remoteRenderer {
    for (final device in devices) {
      if (device.isRenderer && !device.isSelf) return device;
    }
    return null;
  }
}

class JellyboxCloud<S> {
  JellyboxCloud({required CloudHost<S> host});

  static const accountStorageKey = 'continuity_account';

  bool get available => false;

  CloudState get state => const CloudState();

  Stream<CloudState> get states => const Stream<CloudState>.empty();

  Future<void> start({String? benchUrl}) async {}

  Future<void> refresh({String? benchUrl}) async {}

  Future<bool> signIn({
    required String address,
    required String email,
    required String password,
  }) async => false;

  Future<void> signOut({bool revoke = true}) async {}

  Future<bool> linkDevice({
    required String address,
    required void Function(DeviceLinkStart start) onCode,
  }) async => false;

  void cancelDeviceLink() {}

  Future<String?> approveDevice(String code) async => null;

  Future<void> reloadAccount({String? benchUrl}) async {}

  void forgetAccount() {}

  Future<void> networkChanged() async {}

  Future<void> track(Map<String, Object?> event) async {}

  Future<bool> handoffTo(String deviceId) async => false;

  bool? sameBackend(ConductorDevice device) => null;

  Future<void> sendCommand(PlayerCommand command, {Object? value}) async {}

  bool get observing => false;

  Future<bool> playOnRenderer({
    required List<String> itemIds,
    required int index,
    String? albumId,
    String? sourceId,
    Duration position = Duration.zero,
  }) async => false;

  Future<bool> enqueueOnRenderer({
    required List<String> itemIds,
    required bool playNext,
  }) async => false;

  Future<bool> replaceUpcomingOnRenderer({
    required List<String> itemIds,
    String? albumId,
    String? sourceId,
  }) async => false;

  Future<bool> moveOnRenderer(int from, int to) async => false;

  Future<bool> removeOnRenderer(int index) async => false;

  Future<bool> claimHere() async => false;

  Future<void> dispose() async {}
}
