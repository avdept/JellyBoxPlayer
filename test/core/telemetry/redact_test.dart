import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:jplayer/src/core/telemetry/redact.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  test('hides subsonic credentials and keeps the rest of the url', () {
    final redacted = redactSecrets(
      'https://music.example/rest/stream?u=alice&t=4f1c0e&s=9a8b7c'
      '&v=1.16.1&c=JellyBox&id=abc&p=enc:736563726574',
    );

    expect(
      redacted,
      'https://music.example/rest/stream?u=[redacted]&t=[redacted]'
      '&s=[redacted]&v=1.16.1&c=JellyBox&id=abc&p=[redacted]',
    );
  });

  test('hides the encoded location in a loopback proxy url', () {
    final redacted = redactSecrets(
      'http://127.0.0.1:52285/def8d5/stream?l=cmVzdC9zdHJlYW0_dT1hbGljZQ==',
    );

    expect(redacted, 'http://127.0.0.1:52285/def8d5/stream?l=[redacted]');
  });

  test('hides jellyfin api keys whatever their case', () {
    expect(
      redactSecrets(
        'GET /Audio/1/universal?UserId=7&ApiKey=deadbeef&api_key=x',
      ),
      'GET /Audio/1/universal?UserId=7&ApiKey=[redacted]&api_key=[redacted]',
    );
  });

  test('hides the token in an authorization header', () {
    expect(
      redactSecrets(
        'MediaBrowser Client="JellyBox", DeviceId="d1", Token="deadbeef"',
      ),
      'MediaBrowser Client="JellyBox", DeviceId="d1", Token="[redacted]"',
    );
    expect(
      redactSecrets('X-Emby-Token: deadbeef'),
      'X-Emby-Token: [redacted]',
    );
  });

  test('leaves ordinary log lines alone', () {
    const line = '[Connectivity] probe: token refresh failed, s=3 retries';

    expect(redactSecrets(line), line);
  });

  test('scrubs a dart:io error message carrying the request url', () {
    final error = HttpException(
      'Connection closed',
      uri: Uri.parse('https://jf.example/Items/1/Images/Primary?api_key=k1'),
    );

    expect(redactSecrets('$error'), isNot(contains('k1')));
  });

  test('scrubs breadcrumb messages and data, including a bare query', () {
    final breadcrumb = redactBreadcrumb(
      Breadcrumb(
        message: 'loading https://jf.example/Audio/1?ApiKey=k1',
        data: {
          'http.query': 'l=c2VjcmV0&x=1',
          'url': 'http://127.0.0.1:1/s/stream',
          'nested': {
            'token': 'k2',
            'urls': ['https://m.example/rest/ping?u=bob&t=k3'],
          },
        },
      ),
      Hint(),
    )!;

    expect(
      breadcrumb.message,
      'loading https://jf.example/Audio/1?ApiKey=[redacted]',
    );
    expect(breadcrumb.data, {
      'http.query': 'l=[redacted]&x=1',
      'url': 'http://127.0.0.1:1/s/stream',
      'nested': {
        'token': '[redacted]',
        'urls': ['https://m.example/rest/ping?u=[redacted]&t=[redacted]'],
      },
    });
  });

  test('scrubs exception values, messages and breadcrumbs on an event', () {
    final event = redactEvent(
      SentryEvent(
        message: SentryMessage('failed https://m.example/rest/x?t=k1'),
        exceptions: [
          SentryException(
            type: 'HttpException',
            value: 'Connection closed, uri = https://jf.example/a?ApiKey=k2',
          ),
        ],
        breadcrumbs: [Breadcrumb(message: 'GET /b?api_key=k3')],
        request: SentryRequest(
          url: 'https://jf.example/c?ApiKey=k4',
          queryString: 'ApiKey=k5&x=1',
        ),
      ),
      Hint(),
    );

    final text = [
      event.message!.formatted,
      event.exceptions!.single.value,
      event.breadcrumbs!.single.message,
      event.request!.url,
      event.request!.queryString,
    ].join(' ');
    for (final secret in ['k1', 'k2', 'k3', 'k4', 'k5']) {
      expect(text, isNot(contains(secret)));
    }
    expect(event.request!.queryString, 'ApiKey=[redacted]&x=1');
  });
}
