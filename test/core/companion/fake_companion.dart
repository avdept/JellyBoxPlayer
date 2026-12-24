import 'dart:async';
import 'dart:convert';
import 'dart:io';

class FakeCompanion {
  FakeCompanion._(this._server);

  static Future<FakeCompanion> start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final fake = FakeCompanion._(server);
    server.listen(fake._handle);
    return fake;
  }

  final HttpServer _server;
  final uploads = <String, List<int>>{};
  final uploadPaths = <String, String>{};
  final patchSizes = <int>[];
  final createdJobs = <List<String>>[];
  final added = <String>[];
  final deletedJobs = <String>[];
  final validTokens = <String>{};
  int failNextPatches = 0;
  int failPatchAfterBytes = 0;
  String uploadOrigin = '';
  bool approved = false;
  bool pairingExpired = false;
  final _events = <HttpResponse>[];

  String get url => 'http://127.0.0.1:${_server.port}';

  Future<void> close() async {
    for (final e in _events) {
      await e.close();
    }
    await _server.close(force: true);
  }

  void approve(String token) {
    validTokens.add(token);
    approved = true;
    _token = token;
  }

  String? _token;

  Future<void> sendEvent(String event, Object data) async {
    for (final e in _events) {
      e.write('event:$event\ndata:${jsonEncode(data)}\n\n');
      await e.flush();
    }
  }

  bool _authorized(HttpRequest r) {
    final h = r.headers.value('authorization') ?? '';
    return h.startsWith('Bearer ') && validTokens.contains(h.substring(7));
  }

  Future<void> _json(HttpRequest r, int status, Object body) async {
    r.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await r.response.close();
  }

  Future<void> _handle(HttpRequest r) async {
    final path = r.uri.path;
    if (path == '/api/v1/info') {
      return _json(r, 200, {
        'id': 'c1',
        'name': 'nas',
        'version': '1.0.0',
        'can_import': _authorized(r),
        'user': _authorized(r)
            ? {'id': 'u1', 'name': 'owner', 'owner': false, 'device': 'Test'}
            : null,
      });
    }
    if (path == '/api/v1/pair' && r.method == 'POST') {
      return _json(r, 201, {
        'id': 'p1',
        'code': 'ABC123',
        'secret': 's3cret',
        'expires_at': DateTime.now()
            .add(const Duration(minutes: 10))
            .toIso8601String(),
      });
    }
    if (path == '/api/v1/pair/p1') {
      if (r.headers.value('x-pairing-secret') != 's3cret' || pairingExpired) {
        return _json(r, 410, {'error': 'expired', 'code': 'expired'});
      }
      if (!approved) return _json(r, 202, {'status': 'waiting'});
      return _json(r, 200, {'status': 'approved', 'token': _token});
    }
    if (!_authorized(r)) {
      return _json(r, 401, {'error': 'Sign in first.', 'code': 'sign_in'});
    }
    if (path == '/api/v1/device' && r.method == 'DELETE') {
      validTokens.clear();
      r.response.statusCode = 204;
      return r.response.close();
    }
    if (path == '/api/v1/uploads/' && r.method == 'POST') {
      final id = 'up${uploads.length + 1}';
      uploads[id] = [];
      final meta = r.headers.value('upload-metadata') ?? '';
      for (final pair in meta.split(',')) {
        final parts = pair.split(' ');
        if (parts.first == 'relativePath') {
          uploadPaths[id] = utf8.decode(base64.decode(parts[1]));
        }
      }
      await r.drain<void>();
      r.response
        ..statusCode = 201
        ..headers.set('location', '$uploadOrigin/api/v1/uploads/$id');
      return r.response.close();
    }
    if (path.startsWith('/api/v1/uploads/')) {
      final id = path.split('/').last;
      final data = uploads[id]!;
      if (r.method == 'HEAD') {
        r.response.headers.set('upload-offset', '${data.length}');
        return r.response.close();
      }
      final offset = int.parse(r.headers.value('upload-offset')!);
      if (offset != data.length) {
        await r.drain<void>();
        r.response.statusCode = 409;
        return r.response.close();
      }
      var received = 0;
      try {
        await for (final chunk in r) {
          if (failNextPatches > 0 &&
              received + chunk.length > failPatchAfterBytes) {
            final keep = failPatchAfterBytes - received;
            data.addAll(chunk.take(keep));
            failNextPatches--;
            await r.response.detachSocket().then((s) => s.destroy());
            return;
          }
          data.addAll(chunk);
          received += chunk.length;
        }
      } on Object {
        return;
      }
      patchSizes.add(received);
      r.response
        ..statusCode = 204
        ..headers.set('upload-offset', '${data.length}');
      return r.response.close();
    }
    if (path == '/api/v1/jobs' && r.method == 'POST') {
      final body =
          jsonDecode(await utf8.decodeStream(r)) as Map<String, dynamic>;
      final ids = [for (final i in body['uploads'] as List) '$i'];
      createdJobs.add(ids);
      return _json(
        r,
        201,
        job('j1', state: 'analysing', updatedAt: '2026-12-14T10:00:00Z'),
      );
    }
    if (path == '/api/v1/jobs' && r.method == 'GET') {
      return _json(r, 200, [job('j1')]);
    }
    if (path == '/api/v1/jobs/j1' && r.method == 'DELETE') {
      deletedJobs.add('j1');
      r.response.statusCode = 204;
      return r.response.close();
    }
    if (path == '/api/v1/jobs/j1/albums/0/add') {
      final body = await utf8.decodeStream(r);
      added.add(body);
      if (body.isEmpty) {
        return _json(r, 409, {
          'error': 'This album is already in your music folder.',
          'code': 'duplicate',
        });
      }
      return _json(r, 202, job('j1', albumState: 'queued'));
    }
    if (path == '/api/v1/events') {
      r.response
        ..statusCode = 200
        ..headers.contentType = ContentType('text', 'event-stream')
        ..bufferOutput = false
        ..write('event:hello\ndata:{"user":"u1"}\n\n');
      await r.response.flush();
      _events.add(r.response);
      return;
    }
    return _json(r, 404, {'error': 'nope'});
  }

  static Map<String, Object?> job(
    String id, {
    String state = 'needs_review',
    String albumState = '',
    String updatedAt = '2026-12-14T10:00:01Z',
  }) => {
    'id': id,
    'state': state,
    'created_at': '2026-12-14T10:00:00Z',
    'updated_at': updatedAt,
    'ignored': ['notes.txt'],
    'albums': state == 'analysing'
        ? <Object>[]
        : [
            {
              'state': albumState,
              'existing': 'Artist/Album',
              'merged_into': 'Artist',
              'preview': {
                'artist': 'Artist',
                'title': 'Album',
                'year': '1994',
                'tracks': <Map<String, Object>>[{}, {}],
              },
              'match': {'status': 'exact'},
            },
          ],
  };
}
