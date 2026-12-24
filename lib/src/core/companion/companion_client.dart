import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/companion/companion_models.dart';

class CompanionException implements Exception {
  CompanionException(this.message, {this.status, this.code = ''});

  factory CompanionException.from(DioException error) {
    final response = error.response;
    final data = response?.data;
    if (data is Map && data['error'] is String) {
      return CompanionException(
        data['error'] as String,
        status: response?.statusCode,
        code: data['code'] is String ? data['code'] as String : '',
      );
    }
    if (response == null) {
      return CompanionException(S.current.companionUnreachable);
    }
    return CompanionException(
      S.current.companionAnsweredWithError('${response.statusCode}'),
      status: response.statusCode,
    );
  }

  final String message;
  final int? status;
  final String code;

  bool get unauthorized => status == 401;
  bool get expired => status == 410;

  @override
  String toString() => message;
}

typedef ByteRange = Stream<List<int>> Function(int start, int end);

class UploadItem {
  UploadItem({
    required this.relativePath,
    required this.length,
    required this.read,
  });

  final String relativePath;
  final int length;
  final ByteRange read;
}

typedef UploadProgress = void Function(int sent);

class CompanionClient {
  CompanionClient(String baseUrl, {this.token, Dio? dio, String? userAgent})
    : baseUrl = normalizeBaseUrl(baseUrl),
      _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 30),
              headers: {'User-Agent': ?userAgent},
            ),
          );

  static const defaultPort = 4550;
  static const int chunkSize = 1024 * 1024;
  static const List<Duration> _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 3),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 20),
  ];

  final String baseUrl;
  final String? token;
  final Dio _dio;

  static String normalizeBaseUrl(String input) {
    var url = input.trim();
    if (url.isEmpty) return '';
    if (!url.contains('://')) url = 'http://$url';
    final uri = Uri.tryParse(url);
    if (uri == null || uri.host.isEmpty) return '';
    final typedPort = RegExp(r'://[^/?#]*:[0-9]+(?=[/?#]|$)').hasMatch(url);
    final secure = uri.isScheme('https');
    final port = typedPort || secure ? uri.port : defaultPort;
    final path = uri.path.endsWith('/')
        ? uri.path.substring(0, uri.path.length - 1)
        : uri.path;
    final suffix = secure && port == 443 ? '' : ':$port';
    return '${uri.scheme}://${uri.host}$suffix$path';
  }

  Map<String, String> get headers => {
    'X-Jellybox-Companion': '1',
    if (token case final t?) 'Authorization': 'Bearer $t',
  };

  String _api(String path) => '$baseUrl/api/v1$path';

  Future<T> _send<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on DioException catch (error) {
      throw CompanionException.from(error);
    }
  }

  Future<Map<String, dynamic>> _json(
    String method,
    String path, {
    Object? body,
    Map<String, String> extraHeaders = const {},
  }) => _send(() async {
    final response = await _dio.request<Object?>(
      _api(path),
      data: body,
      options: Options(
        method: method,
        headers: {...headers, ...extraHeaders},
        contentType: body == null ? null : Headers.jsonContentType,
      ),
    );
    final data = response.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  });

  Future<CompanionInfo> info() async =>
      CompanionInfo.fromJson(await _json('GET', '/info'));

  Future<PairingRequest> startPairing(String deviceName) async =>
      PairingRequest.fromJson(
        await _json('POST', '/pair', body: {'name': deviceName}),
      );

  Future<String?> pollPairing(PairingRequest request) async {
    final data = await _json(
      'GET',
      '/pair/${request.id}',
      extraHeaders: {'X-Pairing-Secret': request.secret},
    );
    final token = data['token'];
    return token is String && token.isNotEmpty ? token : null;
  }

  Future<void> unpair() => _json('DELETE', '/device');

  Future<List<CompanionJob>> jobs() => _send(() async {
    final response = await _dio.get<Object?>(
      _api('/jobs'),
      options: Options(headers: headers),
    );
    final data = response.data;
    return data is List
        ? [
            for (final j in data)
              if (j is Map<String, dynamic>) CompanionJob.fromJson(j),
          ]
        : <CompanionJob>[];
  });

  Future<CompanionJob> createJob(List<String> uploadIds) async =>
      CompanionJob.fromJson(
        await _json('POST', '/jobs', body: {'uploads': uploadIds}),
      );

  Future<CompanionJob> addAlbum(
    String jobId,
    int index, {
    String? duplicate,
  }) async => CompanionJob.fromJson(
    await _json(
      'POST',
      '/jobs/$jobId/albums/$index/add',
      body: duplicate == null ? null : {'duplicate': duplicate},
    ),
  );

  Future<CompanionJob> skipAlbum(String jobId, int index) async =>
      CompanionJob.fromJson(
        await _json('POST', '/jobs/$jobId/albums/$index/skip'),
      );

  Future<void> deleteJob(String jobId) => _json('DELETE', '/jobs/$jobId');

  String coverUrl(String jobId, CompanionAlbum album) =>
      _api('/jobs/$jobId/albums/${album.index}/cover?r=${album.coverRev}');

  Stream<CompanionEvent> events() {
    final cancel = CancelToken();
    StreamSubscription<String>? lines;
    late final StreamController<CompanionEvent> controller;

    Future<void> start() async {
      final Response<ResponseBody> response;
      try {
        response = await _dio.get<ResponseBody>(
          _api('/events'),
          cancelToken: cancel,
          options: Options(
            headers: {...headers, 'Accept': 'text/event-stream'},
            responseType: ResponseType.stream,
            receiveTimeout: const Duration(minutes: 1),
          ),
        );
      } on DioException catch (error) {
        if (!controller.isClosed && !CancelToken.isCancel(error)) {
          controller.addError(CompanionException.from(error));
          await controller.close();
        }
        return;
      }
      final body = response.data;
      if (body == null || controller.isClosed) return;
      var event = '';
      final data = StringBuffer();
      lines = body.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            (line) {
              if (line.isEmpty) {
                final parsed = CompanionEvent.parse(event, data.toString());
                if (parsed != null && !controller.isClosed) {
                  controller.add(parsed);
                }
                event = '';
                data.clear();
              } else if (line.startsWith('event:')) {
                event = line.substring(6).trim();
              } else if (line.startsWith('data:')) {
                if (data.isNotEmpty) data.write('\n');
                data.write(line.substring(5).trimLeft());
              }
            },
            onError: (Object error) {
              if (controller.isClosed) return;
              controller.addError(
                error is DioException
                    ? CompanionException.from(error)
                    : CompanionException('$error'),
              );
              unawaited(controller.close());
            },
            onDone: () {
              if (!controller.isClosed) unawaited(controller.close());
            },
            cancelOnError: true,
          );
    }

    controller = StreamController<CompanionEvent>(
      onListen: () => unawaited(start()),
      onCancel: () {
        cancel.cancel();
        unawaited(lines?.cancel());
      },
    );
    return controller.stream;
  }

  Future<String> upload(
    UploadItem item, {
    UploadProgress? onProgress,
    CancelToken? cancel,
  }) async {
    final location = await _createUpload(item, cancel);
    var offset = 0;
    var failures = 0;
    while (offset < item.length) {
      final end = min(offset + chunkSize, item.length);
      try {
        offset = await _patch(location, item, offset, end, onProgress, cancel);
        failures = 0;
      } on DioException catch (error) {
        if (CancelToken.isCancel(error)) rethrow;
        final status = error.response?.statusCode;
        if ((status != null &&
                status >= 400 &&
                status < 500 &&
                status != 409) ||
            failures >= _retryDelays.length) {
          throw CompanionException.from(error);
        }
        await Future<void>.delayed(_retryDelays[failures++]);
        offset = await _offset(location, cancel);
      }
    }
    return Uri.parse(location).pathSegments.where((s) => s.isNotEmpty).last;
  }

  Future<String> _createUpload(
    UploadItem item,
    CancelToken? cancel,
  ) => _send(() async {
    final name = item.relativePath.split('/').last;
    final response = await _dio.post<Object?>(
      _api('/uploads/'),
      cancelToken: cancel,
      options: Options(
        headers: {
          ...headers,
          'Tus-Resumable': '1.0.0',
          'Upload-Length': '${item.length}',
          'Upload-Metadata': [
            'filename ${base64.encode(utf8.encode(name))}',
            'relativePath ${base64.encode(utf8.encode(item.relativePath))}',
            'filetype ${base64.encode(utf8.encode('application/octet-stream'))}',
          ].join(','),
        },
      ),
    );
    final location = response.headers.value('location');
    final id = Uri.tryParse(
      location ?? '',
    )?.pathSegments.where((s) => s.isNotEmpty).lastOrNull;
    if (id == null) {
      throw CompanionException(S.current.companionRejectedUpload);
    }
    return _api('/uploads/$id');
  });

  Future<int> _patch(
    String location,
    UploadItem item,
    int start,
    int end,
    UploadProgress? onProgress,
    CancelToken? cancel,
  ) async {
    final response = await _dio.patch<Object?>(
      location,
      data: item.read(start, end),
      cancelToken: cancel,
      onSendProgress: (sent, _) => onProgress?.call(start + sent),
      options: Options(
        sendTimeout: const Duration(minutes: 5),
        headers: {
          ...headers,
          'Tus-Resumable': '1.0.0',
          'Upload-Offset': '$start',
          Headers.contentTypeHeader: 'application/offset+octet-stream',
          Headers.contentLengthHeader: '${end - start}',
        },
      ),
    );
    final offset = int.tryParse(response.headers.value('upload-offset') ?? '');
    onProgress?.call(offset ?? end);
    return offset ?? end;
  }

  Future<int> _offset(String location, CancelToken? cancel) => _send(() async {
    final response = await _dio.head<Object?>(
      location,
      cancelToken: cancel,
      options: Options(headers: {...headers, 'Tus-Resumable': '1.0.0'}),
    );
    return int.tryParse(response.headers.value('upload-offset') ?? '') ?? 0;
  });
}

sealed class CompanionEvent {
  const CompanionEvent();

  static CompanionEvent? parse(String event, String data) {
    try {
      final json = jsonDecode(data);
      return switch (event) {
        'job' when json is Map<String, dynamic> => JobChanged(
          CompanionJob.fromJson(json),
        ),
        'job_deleted' when json is Map<String, dynamic> => JobDeleted(
          '${json['id']}',
        ),
        _ => null,
      };
    } on FormatException {
      return null;
    }
  }
}

class JobChanged extends CompanionEvent {
  const JobChanged(this.job);

  final CompanionJob job;
}

class JobDeleted extends CompanionEvent {
  const JobDeleted(this.id);

  final String id;
}
