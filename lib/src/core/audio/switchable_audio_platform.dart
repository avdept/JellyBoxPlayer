import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';

class SwitchableAudioPlatform extends JustAudioPlatform {
  SwitchableAudioPlatform(this.system) : current = system;

  final JustAudioPlatform system;
  JustAudioPlatform current;
  final _owners = <String, JustAudioPlatform>{};

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) =>
      (_owners[request.id] = current).init(request);

  @override
  Future<DisposePlayerResponse> disposePlayer(DisposePlayerRequest request) =>
      (_owners.remove(request.id) ?? current).disposePlayer(request);

  @override
  Future<DisposeAllPlayersResponse> disposeAllPlayers(
    DisposeAllPlayersRequest request,
  ) async {
    final platforms = {system, current, ..._owners.values};
    _owners.clear();
    await Future.wait([
      for (final platform in platforms) platform.disposeAllPlayers(request),
    ]);
    return DisposeAllPlayersResponse();
  }
}
