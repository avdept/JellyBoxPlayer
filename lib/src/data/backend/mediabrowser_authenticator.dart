import 'package:dio/dio.dart';
import 'package:jplayer/src/data/backend/server_session.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/data/params/params.dart';

ServerSession mediaBrowserSession(
  SignInResultDTO result, {
  required String serverUrl,
}) => ServerSession(
  userId: result.user.id,
  token: result.accessToken,
  serverId: result.serverId.isNotEmpty ? result.serverId : serverUrl,
  serverName: result.user.name,
);

abstract class MediaBrowserAuthenticator extends MediaServerAuthenticator {
  const MediaBrowserAuthenticator(this.dio);

  final Dio dio;

  String userImagePath(String userId);

  @override
  String userImageUrl({required String serverUrl, required String userId}) =>
      '$serverUrl${userImagePath(userId)}';

  @override
  Future<List<PublicUser>> publicUsers({required String serverUrl}) async {
    final response = await dio.get<List<dynamic>>('$serverUrl/Users/Public');
    return [
      for (final entry in response.data ?? const [])
        if (entry case {'Id': final String id, 'Name': final String name})
          PublicUser(
            id: id,
            name: name,
            imageUrl: entry['PrimaryImageTag'] is String
                ? userImageUrl(serverUrl: serverUrl, userId: id)
                : null,
          ),
    ];
  }

  Future<SignInResultDTO> authenticate(
    UserCredentials credentials, {
    required String serverUrl,
  });

  @override
  Future<ServerSession> signIn(
    UserCredentials credentials, {
    required String serverUrl,
  }) async {
    final result = await authenticate(credentials, serverUrl: serverUrl);
    return mediaBrowserSession(result, serverUrl: serverUrl);
  }
}
