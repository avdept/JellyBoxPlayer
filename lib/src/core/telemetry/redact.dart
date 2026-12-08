import 'package:sentry_flutter/sentry_flutter.dart';

const _secretParams = [
  'api_key',
  'apikey',
  'x-emby-token',
  'x-mediabrowser-token',
  'x-plex-token',
  'token',
  'access_token',
  'password',
  'api_sig',
  'sk',
  't',
  's',
  'p',
  'u',
  'l',
];

final _secretParam = RegExp(
  '((?:^|[?&;])(?:${_secretParams.join('|')})=)[^&#\\s"\'<>,]*',
  caseSensitive: false,
);

final _secretAttribute = RegExp(
  r'''(\bToken="|\bX-(?:Emby|MediaBrowser|Plex)-Token:\s*)[^"&,\s]+''',
  caseSensitive: false,
);

String redactSecrets(String text) => text
    .replaceAllMapped(_secretParam, (match) => '${match[1]}[redacted]')
    .replaceAllMapped(_secretAttribute, (match) => '${match[1]}[redacted]');

Breadcrumb? redactBreadcrumb(Breadcrumb? breadcrumb, Hint hint) {
  if (breadcrumb == null) return null;
  final message = breadcrumb.message;
  if (message != null) breadcrumb.message = redactSecrets(message);
  final data = breadcrumb.data;
  if (data != null) breadcrumb.data = _redactMap(data);
  return breadcrumb;
}

SentryEvent redactEvent(SentryEvent event, Hint hint) {
  final message = event.message;
  if (message != null) message.formatted = redactSecrets(message.formatted);
  for (final exception in event.exceptions ?? const <SentryException>[]) {
    final value = exception.value;
    if (value != null) exception.value = redactSecrets(value);
  }
  for (final breadcrumb in event.breadcrumbs ?? const <Breadcrumb>[]) {
    redactBreadcrumb(breadcrumb, hint);
  }
  final request = event.request;
  if (request != null) {
    final url = request.url;
    if (url != null) request.url = redactSecrets(url);
    final query = request.queryString;
    if (query != null) request.queryString = redactSecrets(query);
  }
  return event;
}

Map<String, dynamic> _redactMap(Map<dynamic, dynamic> map) => {
  for (final MapEntry(:key, :value) in map.entries)
    '$key': _secretParams.contains('$key'.toLowerCase()) && value is String
        ? '[redacted]'
        : _redactValue(value),
};

Object? _redactValue(Object? value) => switch (value) {
  final String text => redactSecrets(text),
  final Map<dynamic, dynamic> map => _redactMap(map),
  final List<dynamic> list => [for (final item in list) _redactValue(item)],
  _ => value,
};
