import 'dart:io' show Platform;
import 'dart:math';

import 'package:jplayer/src/core/audio/audio_container_mime.dart';
import 'package:jplayer/src/core/audio/stream_preference.dart';

class DirectPlayRule {
  const DirectPlayRule(
    this.container, {
    this.codecs,
    this.aliases = const <String>{},
  });

  final String container;
  final Set<String>? codecs;
  final Set<String> aliases;

  bool matches({required String? container, String? codec}) {
    if (container == null) return false;
    if (container != this.container && !aliases.contains(container)) {
      return false;
    }
    final allowed = codecs;
    if (allowed == null) return true;
    return codec != null && allowed.contains(codec);
  }

  Iterable<String> get queryEntries {
    final containers = [container, ...aliases];
    final allowed = codecs;
    if (allowed == null) return containers;
    return [
      for (final container in containers)
        for (final codec in allowed) '$container|$codec',
    ];
  }
}

class TranscodeTarget {
  const TranscodeTarget({
    required this.container,
    required this.codec,
    required this.hlsSegmentContainer,
  });

  static const flac = TranscodeTarget(
    container: 'flac',
    codec: 'flac',
    hlsSegmentContainer: 'mp4',
  );

  static const aac = TranscodeTarget(
    container: 'm4a',
    codec: 'aac',
    hlsSegmentContainer: 'ts',
  );

  static const mp3 = TranscodeTarget(
    container: 'mp3',
    codec: 'mp3',
    hlsSegmentContainer: 'ts',
  );

  static const opus = TranscodeTarget(
    container: 'ogg',
    codec: 'opus',
    hlsSegmentContainer: 'mp4',
  );

  final String container;
  final String codec;
  final String hlsSegmentContainer;
}

class StreamTargetProfile {
  const StreamTargetProfile({
    required this.directPlay,
    required this.lossyTranscode,
    required this.losslessTranscode,
    required this.supportsHls,
    this.preferHlsContainers = const {},
    this.lossyOptions = const {},
    this.preference = StreamPreference.original,
    this.toFile = false,
    this.rewrapsOpusToCaf = false,
    this.extensionInPath = false,
    this.maxSampleRate,
    this.maxBitDepth,
    this.maxChannels,
  });

  factory StreamTargetProfile.localPlayer({
    bool? isAndroid,
    bool? isDarwin,
    bool toFile = false,
    bool supportsHls = true,
  }) {
    final android = isAndroid ?? Platform.isAndroid;
    final darwin =
        !android && (isDarwin ?? (Platform.isMacOS || Platform.isIOS));
    final opusToCaf = darwin && toFile;
    return StreamTargetProfile(
      preferHlsContainers: darwin ? const {'flac'} : const {},
      directPlay: [
        const DirectPlayRule('mp3'),
        const DirectPlayRule('aac'),
        DirectPlayRule(
          'm4a',
          codecs: android
              ? const {'aac'}
              : const {'aac', 'alac', 'ac3', 'eac3'},
          aliases: const {'m4b'},
        ),
        const DirectPlayRule('flac'),
        const DirectPlayRule('wav'),
        if (!darwin) ...[
          const DirectPlayRule(
            'ogg',
            codecs: {'vorbis', 'opus'},
            aliases: {'oga'},
          ),
          const DirectPlayRule('opus'),
        ] else if (opusToCaf) ...[
          const DirectPlayRule('ogg', codecs: {'opus'}, aliases: {'oga'}),
          const DirectPlayRule('opus'),
        ],
        if (!android) const DirectPlayRule('aiff', aliases: {'aif'}),
      ],
      lossyTranscode: TranscodeTarget.aac,
      lossyOptions: darwin && !opusToCaf
          ? const {}
          : const {TranscodeTarget.opus},
      losslessTranscode: TranscodeTarget.flac,
      supportsHls: supportsHls,
      toFile: toFile,
      rewrapsOpusToCaf: opusToCaf,
    );
  }

  factory StreamTargetProfile.download({bool? isAndroid}) =>
      StreamTargetProfile.localPlayer(
        isAndroid: isAndroid,
        supportsHls: false,
        toFile: true,
      );

  factory StreamTargetProfile.renderer({
    required Set<String> sinkMimeTypes,
  }) {
    final containers = {
      for (final mimeType in sinkMimeTypes) ...containersForMimeType(mimeType),
    };
    if (containers.isEmpty) containers.add('mp3');

    TranscodeTarget pick(List<TranscodeTarget> preferences) =>
        preferences.firstWhere(
          (target) => containers.contains(target.container),
          orElse: () => TranscodeTarget.mp3,
        );

    return StreamTargetProfile(
      directPlay: [
        if (containers.contains('mp3')) const DirectPlayRule('mp3'),
        if (containers.contains('flac')) const DirectPlayRule('flac'),
        if (containers.contains('wav')) const DirectPlayRule('wav'),
        if (containers.contains('m4a'))
          const DirectPlayRule('m4a', codecs: {'aac'}, aliases: {'m4b'}),
        if (containers.contains('aac')) const DirectPlayRule('aac'),
        if (containers.contains('ogg'))
          const DirectPlayRule('ogg', aliases: {'oga'}),
        if (containers.contains('aiff'))
          const DirectPlayRule('aiff', aliases: {'aif'}),
      ],
      lossyTranscode: pick([
        TranscodeTarget.mp3,
        TranscodeTarget.aac,
        TranscodeTarget.flac,
      ]),
      losslessTranscode: containers.contains('flac')
          ? TranscodeTarget.flac
          : null,
      supportsHls: false,
    );
  }

  final List<DirectPlayRule> directPlay;
  final TranscodeTarget lossyTranscode;
  final TranscodeTarget? losslessTranscode;
  final bool supportsHls;
  final Set<String> preferHlsContainers;
  final Set<TranscodeTarget> lossyOptions;
  final StreamPreference preference;
  final bool toFile;
  final bool rewrapsOpusToCaf;
  final bool extensionInPath;
  final int? maxSampleRate;
  final int? maxBitDepth;
  final int? maxChannels;

  static const _maxLossyBitRate = 320;

  int? get maxBitRate {
    final cap = preference.maxBitRate;
    if (cap == null ||
        preference.codec == null ||
        preferredLossyTarget != null) {
      return cap;
    }
    return min(cap * 3 ~/ 2, max(cap, _maxLossyBitRate));
  }

  bool exceedsLimits({int? sampleRate, int? bitDepth, int? channels}) {
    bool over(int? value, int? limit) =>
        value != null && limit != null && value > limit;
    return over(sampleRate, maxSampleRate) ||
        over(bitDepth, maxBitDepth) ||
        over(channels, maxChannels);
  }

  StreamTargetProfile constrained({
    bool? extensionInPath,
    int? maxSampleRate,
    int? maxBitDepth,
    int? maxChannels,
  }) => StreamTargetProfile(
    directPlay: directPlay,
    lossyTranscode: lossyTranscode,
    losslessTranscode: losslessTranscode,
    supportsHls: supportsHls,
    preferHlsContainers: preferHlsContainers,
    lossyOptions: lossyOptions,
    preference: preference,
    toFile: toFile,
    rewrapsOpusToCaf: rewrapsOpusToCaf,
    extensionInPath: extensionInPath ?? this.extensionInPath,
    maxSampleRate: maxSampleRate ?? this.maxSampleRate,
    maxBitDepth: maxBitDepth ?? this.maxBitDepth,
    maxChannels: maxChannels ?? this.maxChannels,
  );

  TranscodeTarget? get preferredLossyTarget {
    final codec = preference.codec;
    return codec != null && lossyOptions.contains(codec) ? codec : null;
  }

  TranscodeTarget get lossyTarget => preferredLossyTarget ?? lossyTranscode;

  StreamTargetProfile withPreference(StreamPreference preference) =>
      StreamTargetProfile(
        directPlay: directPlay,
        lossyTranscode: lossyTranscode,
        losslessTranscode: losslessTranscode,
        supportsHls: supportsHls,
        preferHlsContainers: preferHlsContainers,
        lossyOptions: lossyOptions,
        preference: preference,
        toFile: toFile,
        rewrapsOpusToCaf: rewrapsOpusToCaf,
        extensionInPath: extensionInPath,
        maxSampleRate: maxSampleRate,
        maxBitDepth: maxBitDepth,
        maxChannels: maxChannels,
      );

  StreamTargetProfile withoutLosslessTranscode() => StreamTargetProfile(
    directPlay: directPlay,
    lossyTranscode: lossyTranscode.container == 'flac'
        ? TranscodeTarget.mp3
        : lossyTranscode,
    losslessTranscode: null,
    supportsHls: supportsHls,
    preferHlsContainers: preferHlsContainers,
    lossyOptions: lossyOptions,
    preference: preference,
    toFile: toFile,
    rewrapsOpusToCaf: rewrapsOpusToCaf,
    extensionInPath: extensionInPath,
    maxSampleRate: maxSampleRate,
    maxBitDepth: maxBitDepth,
    maxChannels: maxChannels,
  );

  StreamTargetProfile withoutHls() => StreamTargetProfile(
    directPlay: directPlay,
    lossyTranscode: lossyTranscode,
    losslessTranscode: losslessTranscode,
    supportsHls: false,
    lossyOptions: lossyOptions,
    preference: preference,
    toFile: toFile,
    rewrapsOpusToCaf: rewrapsOpusToCaf,
    extensionInPath: extensionInPath,
    maxSampleRate: maxSampleRate,
    maxBitDepth: maxBitDepth,
    maxChannels: maxChannels,
  );

  bool prefersHls({required String? container}) =>
      container != null && preferHlsContainers.contains(container);

  String get directPlayContainers =>
      directPlay.expand((rule) => rule.queryEntries).join(',');

  bool canDirectPlay({required String? container, String? codec}) => directPlay
      .any((rule) => rule.matches(container: container, codec: codec));

  TranscodeTarget transcodeFor({required bool isLossless}) =>
      isLossless ? (losslessTranscode ?? lossyTarget) : lossyTarget;
}
