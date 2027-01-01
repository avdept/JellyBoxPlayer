@TestOn('mac-os')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/mpv/mpv_audio_platform.dart';
import 'package:jplayer/src/core/audio/switchable_audio_platform.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_platform_interface/just_audio_platform_interface.dart';
import 'package:mpv_audio_kit/mpv_audio_kit.dart' show MpvAudioKit;

class _CountingPlatform extends MpvAudioPlatform {
  _CountingPlatform() : super(audioDriver: 'null');

  final open = <String>{};
  var opened = 0;

  @override
  Future<AudioPlayerPlatform> init(InitRequest request) {
    open.add(request.id);
    opened++;
    return super.init(request);
  }

  @override
  Future<DisposePlayerResponse> disposePlayer(DisposePlayerRequest request) {
    open.remove(request.id);
    return super.disposePlayer(request);
  }
}

Uint8List _wav(int seconds) {
  const rate = 8000;
  final bytes = rate * 2 * seconds;
  final data = ByteData(44 + bytes);
  void text(int at, String value) {
    for (final (i, unit) in value.codeUnits.indexed) {
      data.setUint8(at + i, unit);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + bytes, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, rate, Endian.little)
    ..setUint32(28, rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, bytes, Endian.little);
  return data.buffer.asUint8List();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    '- one player moves to the other platform and back mid-song',
    () async {
      MpvAudioKit.ensureInitialized();
      final dir = await Directory.systemTemp.createTemp('switchable');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/song.wav')..writeAsBytesSync(_wav(60));
      final first = _CountingPlatform();
      final second = _CountingPlatform();
      final platform = SwitchableAudioPlatform(first);
      JustAudioPlatform.instance = platform;
      final player = AudioPlayer(
        handleInterruptions: false,
        handleAudioSessionActivation: false,
      );
      addTearDown(player.dispose);

      Future<void> playFrom(Duration position) async {
        await player.setAudioSources(
          [AudioSource.uri(file.uri, tag: 'song')],
          initialPosition: position,
        );
        final started = player.play();
        final deadline = DateTime.now().add(const Duration(seconds: 8));
        while (player.position <= position + const Duration(seconds: 1)) {
          if (DateTime.now().isAfter(deadline)) {
            fail('no progress from $position: ${player.playerState}');
          }
          await Future<void>.delayed(const Duration(milliseconds: 20));
        }
        expect(
          player.position,
          lessThan(position + const Duration(seconds: 4)),
        );
        await player.stop();
        await started;
      }

      await playFrom(const Duration(seconds: 5));
      expect(first.opened, 1);
      expect(first.open, isEmpty);

      platform.current = second;
      await playFrom(const Duration(seconds: 20));
      expect((first.opened, second.opened), (1, 1));
      expect(second.open, isEmpty);

      await player.setAudioSources([AudioSource.uri(file.uri, tag: 'song')]);
      expect(second.open, hasLength(1));
      platform.current = first;
      await player.stop();
      expect(second.open, isEmpty);

      await playFrom(const Duration(seconds: 30));
      expect((first.opened, second.opened), (2, 2));
    },
  );
}
