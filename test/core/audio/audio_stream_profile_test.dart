import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/audio_stream_profile.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';
import 'package:jplayer/src/domain/models/library_item/audio_source_info.dart';

const opus128 = StreamPreference(
  maxBitRate: 128,
  codec: TranscodeTarget.opus,
);

void main() {
  group('AudioStreamProfile', () {
    test('routes ALAC on Android through a lossless HLS transcode', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'm4a',
        sourceCodec: 'alac',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.transcodingAudioCodec, 'flac');
      expect(profile.hlsSegmentContainer, 'mp4');
      expect(profile.outputContainer, 'flac');
    });

    test('transcodes a source above the renderer limits, losslessly', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/mpeg', 'audio/flac'},
      ).constrained(maxSampleRate: 48000, maxBitDepth: 24, maxChannels: 2);

      final hiRes = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceSampleRate: 96000,
        sourceBitDepth: 24,
        sourceChannels: 2,
        target: target,
      );
      final cd = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceSampleRate: 44100,
        sourceBitDepth: 16,
        sourceChannels: 2,
        target: target,
      );
      final unknown = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: target,
      );

      expect(hiRes.requiresTranscode, isTrue);
      expect(hiRes.transcodingAudioCodec, 'flac');
      expect(hiRes.outputContainer, 'flac');
      expect(hiRes.sampleRateCap, 48000);
      expect(hiRes.channelCap, isNull);
      expect(cd.requiresTranscode, isFalse);
      expect(cd.sampleRateCap, isNull);
      expect(unknown.requiresTranscode, isFalse);
    });

    test('goes lossy when only the bit depth is over the limit', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/mpeg', 'audio/flac'},
      ).constrained(maxBitDepth: 16, maxChannels: 2);

      final deep = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceSampleRate: 44100,
        sourceBitDepth: 24,
        target: target,
      );
      final wide = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceChannels: 6,
        target: target,
      );

      expect(deep.requiresTranscode, isTrue);
      expect(deep.transcodingAudioCodec, 'mp3');
      expect(deep.sampleRateCap, isNull);
      expect(wide.transcodingAudioCodec, 'flac');
      expect(wide.channelCap, 2);
    });

    test('direct-plays ALAC everywhere else', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'm4a',
        sourceCodec: 'alac',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'm4a');
    });

    test('direct-plays FLAC on Android', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'flac');
      expect(profile.useHls, isFalse);
    });

    test('streams FLAC over HLS on Apple platforms without transcoding', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: StreamTargetProfile.localPlayer(
          isAndroid: false,
          isDarwin: true,
        ),
      );

      expect(profile.useHls, isTrue);
      expect(profile.requiresTranscode, isFalse);
      expect(profile.hlsSegmentContainer, 'mp4');
      expect(profile.transcodingAudioCodec, 'flac');
      expect(profile.outputMimeType, 'application/vnd.apple.mpegurl');
    });

    test('leaves lossy sources on Apple platforms direct', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'mp3',
        sourceCodec: 'mp3',
        target: StreamTargetProfile.localPlayer(
          isAndroid: false,
          isDarwin: true,
        ),
      );

      expect(profile.useHls, isFalse);
      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'mp3');
    });

    test('downloads FLAC directly on Apple platforms, never over HLS', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: StreamTargetProfile.download(isAndroid: false),
      );

      expect(profile.useHls, isFalse);
      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'flac');
    });

    test('direct-plays AAC-in-m4a on Android', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'm4a',
        sourceCodec: 'aac',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.directPlayContainers, contains('m4a|aac'));
    });

    test('sends an unsupported lossy source to AAC in TS segments', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'wma',
        sourceCodec: 'wma',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.transcodingAudioCodec, 'aac');
      expect(profile.hlsSegmentContainer, 'ts');
    });

    test('direct-plays Ogg Vorbis and Opus on Android', () {
      for (final (container, codec) in [
        ('ogg', 'vorbis'),
        ('ogg', 'opus'),
        ('opus', 'opus'),
      ]) {
        final profile = AudioStreamProfile.forSource(
          sourceContainer: container,
          sourceCodec: codec,
          target: StreamTargetProfile.localPlayer(isAndroid: true),
        );

        expect(profile.requiresTranscode, isFalse);
        expect(profile.outputContainer, container);
      }
    });
    test('never streams over HLS for a download target', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'wma',
        sourceCodec: 'wma',
        target: StreamTargetProfile.download(isAndroid: true),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.useHls, isFalse);
      expect(profile.outputContainer, 'm4a');
      expect(profile.outputMimeType, 'audio/mp4');
    });

    test('reports the playlist mime type while streaming over HLS', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'wma',
        sourceCodec: 'wma',
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      expect(profile.useHls, isTrue);
      expect(profile.outputMimeType, 'application/vnd.apple.mpegurl');
    });

    test('transcodes everything to mp3 for an mp3-only renderer', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/mpeg'},
      );

      final lossless = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: target,
      );
      final lossy = AudioStreamProfile.forSource(
        sourceContainer: 'ogg',
        sourceCodec: 'vorbis',
        target: target,
      );

      expect(lossless.requiresTranscode, isTrue);
      expect(lossless.useHls, isFalse);
      expect(lossless.transcodingContainer, 'mp3');
      expect(lossless.outputMimeType, 'audio/mpeg');
      expect(lossy.transcodingContainer, 'mp3');
    });

    test('direct-plays FLAC on a renderer that advertises it', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        target: StreamTargetProfile.renderer(
          sinkMimeTypes: const {'audio/mpeg', 'audio/x-flac'},
        ),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'flac');
      expect(profile.outputMimeType, 'audio/flac');
    });
  });

  group('AudioStreamProfile with a bitrate cap', () {
    StreamTargetProfile capped(int kbps, {bool isAndroid = false}) =>
        StreamTargetProfile.localPlayer(
          isAndroid: isAndroid,
        ).withPreference(StreamPreference(maxBitRate: kbps));

    test('transcodes a lossless source to the lossy target', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceBitRate: 1800000,
        target: capped(192),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.transcodingAudioCodec, 'aac');
      expect(profile.transcodingContainer, 'm4a');
      expect(profile.bitRateCap, 192);
      expect(profile.useHls, isTrue);
    });

    test('keeps ALAC on Android lossy under a cap', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'm4a',
        sourceCodec: 'alac',
        sourceBitRate: 900000,
        target: capped(128, isAndroid: true),
      );

      expect(profile.transcodingAudioCodec, 'aac');
      expect(profile.transcodesLossless, isFalse);
    });

    test('direct-plays a source at or under the cap', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'mp3',
        sourceCodec: 'mp3',
        sourceBitRate: 320000,
        target: capped(320),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.outputContainer, 'mp3');
    });

    test('transcodes a source over the cap even when it could direct play', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'mp3',
        sourceCodec: 'mp3',
        sourceBitRate: 320000,
        target: capped(128),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.bitRateCap, 128);
    });

    test('transcodes a source of unknown bitrate', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'mp3',
        sourceCodec: 'mp3',
        target: capped(128),
      );

      expect(profile.requiresTranscode, isTrue);
    });

    test('leaves an uncapped target as it was', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'mp3',
        sourceCodec: 'mp3',
        target: StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(profile.requiresTranscode, isFalse);
      expect(profile.bitRateCap, isNull);
    });

    test('transcodes to Opus in Ogg, with fMP4 segments over HLS', () {
      for (final isAndroid in [true, false]) {
        final profile = AudioStreamProfile.forSource(
          sourceContainer: 'flac',
          sourceCodec: 'flac',
          sourceBitRate: 1000000,
          target: StreamTargetProfile.localPlayer(
            isAndroid: isAndroid,
            isDarwin: false,
          ).withPreference(opus128),
        );

        expect(profile.transcodingAudioCodec, 'opus');
        expect(profile.transcodingContainer, 'ogg');
        expect(profile.hlsSegmentContainer, 'mp4');
      }
    });

    test('keeps AAC on Apple platforms when Opus is preferred', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceBitRate: 1000000,
        target: StreamTargetProfile.localPlayer(
          isAndroid: false,
          isDarwin: true,
        ).withPreference(opus128),
      );

      expect(profile.transcodingAudioCodec, 'aac');
      expect(profile.hlsSegmentContainer, 'ts');
    });

    test('ignores a codec the target does not offer', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceBitRate: 1000000,
        target: StreamTargetProfile.localPlayer(isAndroid: false)
            .withPreference(
              const StreamPreference(
                maxBitRate: 128,
                codec: TranscodeTarget.mp3,
              ),
            ),
      );

      expect(profile.transcodingAudioCodec, 'aac');
    });

    test('still transcodes lossless to FLAC when Opus is preferred', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'm4a',
        sourceCodec: 'alac',
        target: StreamTargetProfile.localPlayer(
          isAndroid: true,
        ).withPreference(const StreamPreference(codec: TranscodeTarget.opus)),
      );

      expect(profile.transcodingAudioCodec, 'flac');
    });
  });

  group('AudioStreamProfile.deliveredQuality', () {
    const hiRes = AudioSourceInfo(
      container: 'flac',
      codec: 'flac',
      bitRate: 3000000,
      sampleRate: 96000,
      bitDepth: 24,
      channels: 2,
    );

    AudioStreamProfile profileFor(StreamTargetProfile target) =>
        AudioStreamProfile.forSource(
          sourceContainer: hiRes.container,
          sourceCodec: hiRes.codec,
          sourceBitRate: hiRes.bitRate,
          target: target,
        );

    test('is the source when nothing is transcoded', () {
      final profile = profileFor(
        StreamTargetProfile.localPlayer(isAndroid: false),
      );

      expect(profile.deliveredQuality(hiRes, transcodes: false), hiRes);
    });

    test('reports the capped bitrate and a lossy sample rate', () {
      final profile = profileFor(
        StreamTargetProfile.localPlayer(
          isAndroid: false,
        ).withPreference(const StreamPreference(maxBitRate: 192)),
      );

      final delivered = profile.deliveredQuality(hiRes, transcodes: true);

      expect(delivered.codec, 'aac');
      expect(delivered.bitRate, 192000);
      expect(delivered.sampleRate, 48000);
      expect(delivered.bitDepth, isNull);
    });

    test('never reports more than the server can encode', () {
      final profile = profileFor(
        StreamTargetProfile.localPlayer(
          isAndroid: false,
        ).withPreference(const StreamPreference(maxBitRate: 320)),
      );

      final delivered = profile.deliveredQuality(
        hiRes,
        transcodes: true,
        bitRateCeiling: 256,
      );

      expect(delivered.bitRate, 256000);
    });

    test('reports 48 kHz for an Opus transcode', () {
      final profile = AudioStreamProfile.forSource(
        sourceContainer: 'flac',
        sourceCodec: 'flac',
        sourceBitRate: 1000000,
        target: StreamTargetProfile.localPlayer(
          isAndroid: true,
        ).withPreference(opus128),
      );

      final delivered = profile.deliveredQuality(hiRes, transcodes: true);
      expect(delivered.codec, 'opus');
      expect(delivered.sampleRate, 48000);
      expect(delivered.bitRate, 128000);
    });

    test('never reports more than a lossy source holds', () {
      const opus = AudioSourceInfo(
        container: 'wma',
        codec: 'wma',
        bitRate: 92000,
        sampleRate: 48000,
        channels: 2,
      );
      final profile = AudioStreamProfile.forSource(
        sourceContainer: opus.container,
        sourceCodec: opus.codec,
        sourceBitRate: opus.bitRate,
        target: StreamTargetProfile.localPlayer(
          isAndroid: false,
        ).withPreference(const StreamPreference(maxBitRate: 128)),
      );

      expect(profile.requiresTranscode, isTrue);
      expect(profile.deliveredQuality(opus, transcodes: true).bitRate, 92000);
    });

    test('keeps the source resolution through a lossless transcode', () {
      const alac = AudioSourceInfo(
        container: 'm4a',
        codec: 'alac',
        bitRate: 900000,
        sampleRate: 44100,
        bitDepth: 16,
      );
      final profile = AudioStreamProfile.forSource(
        sourceContainer: alac.container,
        sourceCodec: alac.codec,
        sourceBitRate: alac.bitRate,
        target: StreamTargetProfile.localPlayer(isAndroid: true),
      );

      final delivered = profile.deliveredQuality(alac, transcodes: true);

      expect(delivered.codec, 'flac');
      expect(delivered.bitRate, 900000);
      expect(delivered.sampleRate, 44100);
      expect(delivered.bitDepth, 16);
    });
  });
}
