final _schemeRegExp = RegExp('^https?://', caseSensitive: false);

String normalizeServerUrl(String url) {
  final trimmed = url.trim();
  if (_schemeRegExp.hasMatch(trimmed)) return trimmed;
  return 'http://$trimmed';
}

List<String> serverUrlCandidates(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return const [];
  if (_schemeRegExp.hasMatch(trimmed)) return [trimmed];
  return ['http://$trimmed', 'https://$trimmed'];
}
