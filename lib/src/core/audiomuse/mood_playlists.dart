import 'dart:convert';

const moodPlaylistSuffix = '_automatic';

const _moodCoverKeyPrefix = 'mood:';

String? moodNameOf(String playlistName) {
  final trimmed = playlistName.trim();
  if (!trimmed.toLowerCase().endsWith(moodPlaylistSuffix)) return null;
  final name = tidyMoodName(
    trimmed.substring(0, trimmed.length - moodPlaylistSuffix.length),
  );
  return name.isEmpty ? null : name;
}

String tidyMoodName(String name) =>
    name.replaceAll('_', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

String moodCoverKey(String moodName) =>
    '$_moodCoverKeyPrefix${moodName.trim().toLowerCase()}';

bool isMoodCoverKey(String key) => key.startsWith(_moodCoverKeyPrefix);

int moodCoverSeed(String moodName) {
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(moodName.trim().toLowerCase())) {
    hash = ((hash ^ byte) * 0x01000193) & 0x7fffffff;
  }
  return hash;
}
