String audioQualityLabel({String? codec, int? bitRate, int? sampleRate}) {
  final bitrateLabel = bitRate != null
      ? '${(bitRate / 1000).round()}kbps'
      : null;
  final freqLabel = sampleRate != null
      ? '${(sampleRate / 1000.0).toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '')}kHz'
      : null;
  final qualityParts = [?bitrateLabel, ?freqLabel].join('/');
  return [
    ?codec?.toUpperCase(),
    if (qualityParts.isNotEmpty) qualityParts,
  ].join(' ');
}
