import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';
import 'package:jplayer/src/core/audio/stream_target_profile.dart';

void main() {
  group('StreamTargetProfile.localPlayer', () {
    test('- pins m4a to AAC on Android and allows ALAC elsewhere', () {
      final android = StreamTargetProfile.localPlayer(isAndroid: true);
      final desktop = StreamTargetProfile.localPlayer(isAndroid: false);

      expect(android.directPlayContainers, contains('m4a|aac'));
      expect(android.directPlayContainers, isNot(contains('alac')));
      expect(desktop.directPlayContainers, contains('m4a|alac'));

      expect(
        android.canDirectPlay(container: 'm4a', codec: 'alac'),
        isFalse,
      );
      expect(
        desktop.canDirectPlay(container: 'm4a', codec: 'alac'),
        isTrue,
      );
    });

    test('- direct-plays Dolby Digital in m4a everywhere but Android', () {
      final android = StreamTargetProfile.localPlayer(isAndroid: true);
      final desktop = StreamTargetProfile.localPlayer(isAndroid: false);

      expect(android.canDirectPlay(container: 'm4a', codec: 'eac3'), isFalse);
      expect(desktop.canDirectPlay(container: 'm4a', codec: 'eac3'), isTrue);
      expect(desktop.canDirectPlay(container: 'm4a', codec: 'ac3'), isTrue);
      expect(desktop.directPlayContainers, contains('m4a|eac3'));
    });

    test('- offers AIFF direct play everywhere but Android', () {
      expect(
        StreamTargetProfile.localPlayer(
          isAndroid: true,
        ).canDirectPlay(container: 'aiff', codec: 'pcm'),
        isFalse,
      );
      expect(
        StreamTargetProfile.localPlayer(
          isAndroid: false,
        ).canDirectPlay(container: 'aiff', codec: 'pcm'),
        isTrue,
      );
    });

    test('- direct-plays containers that carry a single codec regardless of '
        'the reported codec', () {
      final target = StreamTargetProfile.localPlayer(isAndroid: true);

      expect(target.canDirectPlay(container: 'mp3'), isTrue);
      expect(target.canDirectPlay(container: 'flac'), isTrue);
      expect(target.canDirectPlay(container: 'wav'), isTrue);
      expect(target.canDirectPlay(container: null), isFalse);
    });

    test('- direct-plays Ogg Vorbis and Opus on Android', () {
      final target = StreamTargetProfile.localPlayer(isAndroid: true);

      expect(target.canDirectPlay(container: 'ogg', codec: 'vorbis'), isTrue);
      expect(target.canDirectPlay(container: 'oga', codec: 'opus'), isTrue);
      expect(target.canDirectPlay(container: 'opus', codec: 'opus'), isTrue);
      expect(target.canDirectPlay(container: 'ogg'), isFalse);
      expect(target.canDirectPlay(container: 'ogg', codec: 'flac'), isFalse);
      expect(target.directPlayContainers, contains('ogg|vorbis'));
      expect(target.directPlayContainers, contains('ogg|opus'));
      expect(target.directPlayContainers, contains('opus'));
    });

    test('- on Apple, offers Opus and Ogg Opus files only for downloads, '
        'which are repackaged to CAF', () {
      final stream = StreamTargetProfile.localPlayer(
        isAndroid: false,
        isDarwin: true,
      );
      final download = StreamTargetProfile.localPlayer(
        isAndroid: false,
        isDarwin: true,
        toFile: true,
      );
      const opus = StreamPreference(codec: TranscodeTarget.opus);

      expect(stream.rewrapsOpusToCaf, isFalse);
      expect(stream.canDirectPlay(container: 'ogg', codec: 'opus'), isFalse);
      expect(stream.canDirectPlay(container: 'opus', codec: 'opus'), isFalse);
      expect(stream.withPreference(opus).lossyTarget, TranscodeTarget.aac);

      expect(download.rewrapsOpusToCaf, isTrue);
      expect(download.canDirectPlay(container: 'ogg', codec: 'opus'), isTrue);
      expect(download.canDirectPlay(container: 'opus', codec: 'opus'), isTrue);
      expect(
        download.canDirectPlay(container: 'ogg', codec: 'vorbis'),
        isFalse,
      );
      expect(download.withPreference(opus).lossyTarget, TranscodeTarget.opus);
      expect(
        download.withPreference(opus).withoutLosslessTranscode().lossyTarget,
        TranscodeTarget.opus,
      );
    });

    test('- never repackages to CAF off Apple', () {
      for (final isAndroid in [true, false]) {
        final download = StreamTargetProfile.localPlayer(
          isAndroid: isAndroid,
          isDarwin: false,
          toFile: true,
        );
        expect(download.rewrapsOpusToCaf, isFalse);
      }
    });

    test('- raises the cap when Opus was asked for but AAC streams', () {
      int? capFor(int? kbps, {required bool isDarwin, bool toFile = false}) =>
          StreamTargetProfile.localPlayer(
                isAndroid: false,
                isDarwin: isDarwin,
                toFile: toFile,
              )
              .withPreference(
                StreamPreference(
                  maxBitRate: kbps,
                  codec: TranscodeTarget.opus,
                ),
              )
              .maxBitRate;

      expect(capFor(64, isDarwin: true), 96);
      expect(capFor(128, isDarwin: true), 192);
      expect(capFor(256, isDarwin: true), 320);
      expect(capFor(320, isDarwin: true), 320);
      expect(capFor(null, isDarwin: true), isNull);
      expect(capFor(128, isDarwin: true, toFile: true), 128);
      expect(capFor(128, isDarwin: false), 128);
    });

    test('- keeps the cap when no codec was asked for', () {
      final target = StreamTargetProfile.localPlayer(
        isAndroid: false,
        isDarwin: true,
      ).withPreference(const StreamPreference(maxBitRate: 128));

      expect(target.maxBitRate, 128);
    });

    test('- keeps lossless sources lossless and lossy sources in AAC', () {
      final target = StreamTargetProfile.localPlayer(isAndroid: true);

      expect(target.transcodeFor(isLossless: true).codec, 'flac');
      expect(target.transcodeFor(isLossless: false).codec, 'aac');
      expect(target.supportsHls, isTrue);
    });
  });

  group('StreamTargetProfile.download', () {
    test('- keeps the platform rules but never allows HLS', () {
      final target = StreamTargetProfile.download(isAndroid: true);

      expect(target.supportsHls, isFalse);
      expect(target.directPlayContainers, contains('m4a|aac'));
      expect(target.canDirectPlay(container: 'm4a', codec: 'alac'), isFalse);
    });
  });

  group('StreamTargetProfile.renderer', () {
    test('- maps a sink protocol info list onto direct-play containers', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {
          'audio/mpeg',
          'audio/x-flac',
          'audio/mp4',
          'audio/x-wav',
        },
      );

      expect(target.supportsHls, isFalse);
      expect(target.canDirectPlay(container: 'mp3'), isTrue);
      expect(target.canDirectPlay(container: 'flac'), isTrue);
      expect(target.canDirectPlay(container: 'wav'), isTrue);
      expect(target.canDirectPlay(container: 'm4a', codec: 'aac'), isTrue);
      expect(target.canDirectPlay(container: 'm4b', codec: 'aac'), isTrue);
      expect(target.canDirectPlay(container: 'm4a', codec: 'alac'), isFalse);
      expect(target.canDirectPlay(container: 'ogg'), isFalse);
      expect(target.transcodeFor(isLossless: true).container, 'flac');
      expect(target.transcodeFor(isLossless: false).container, 'mp3');
    });

    test('- falls back to mp3 when the device advertises nothing usable', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'video/mpeg', 'image/jpeg'},
      );

      expect(target.directPlayContainers, 'mp3');
      expect(target.transcodeFor(isLossless: true).container, 'mp3');
      expect(target.transcodeFor(isLossless: false).container, 'mp3');
    });

    test('- transcodes to FLAC on a device that only takes FLAC', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/flac'},
      );

      expect(target.canDirectPlay(container: 'mp3'), isFalse);
      expect(target.transcodeFor(isLossless: true).container, 'flac');
      expect(target.transcodeFor(isLossless: false).container, 'flac');
    });
    test('- can be told to transcode lossy only', () {
      final flacOnly = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/flac'},
      ).withoutLosslessTranscode();
      final usual = StreamTargetProfile.renderer(
        sinkMimeTypes: const {'audio/mpeg', 'audio/flac'},
      ).withoutLosslessTranscode();

      expect(flacOnly.transcodeFor(isLossless: true).container, 'mp3');
      expect(usual.transcodeFor(isLossless: true).container, 'mp3');
      expect(usual.transcodeFor(isLossless: false).container, 'mp3');
      expect(usual.canDirectPlay(container: 'flac'), isTrue);
    });

    test('- reads a real Samsung DMR sink list', () {
      final target = StreamTargetProfile.renderer(
        sinkMimeTypes: const {
          'audio/3ga',
          'audio/3gpp',
          'audio/L16',
          'audio/mp4',
          'audio/mpeg',
          'audio/ogg',
          'audio/vnd.dlna.adts',
          'audio/vnd.dolby.dd-raw',
          'audio/x-flac',
          'audio/x-m4a',
          'audio/x-ms-wma',
          'audio/x-sony-oma',
          'audio/x-wav',
        },
      );

      expect(
        target.directPlayContainers,
        'mp3,flac,wav,m4a|aac,m4b|aac,aac,ogg,oga',
      );
      expect(target.canDirectPlay(container: 'flac'), isTrue);
      expect(target.canDirectPlay(container: 'ogg', codec: 'vorbis'), isTrue);
      expect(target.canDirectPlay(container: 'm4a', codec: 'alac'), isFalse);
      expect(target.transcodeFor(isLossless: true).container, 'flac');
      expect(target.transcodeFor(isLossless: false).container, 'mp3');
    });
  });
}
