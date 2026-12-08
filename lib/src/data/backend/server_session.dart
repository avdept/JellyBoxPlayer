import 'package:jplayer/src/data/params/params.dart';

class ServerSession {
  const ServerSession({
    required this.userId,
    required this.token,
    required this.serverId,
    this.serverName,
    this.userName,
  });

  final String userId;
  final String token;
  final String serverId;
  final String? serverName;
  final String? userName;
}

class PublicUser {
  const PublicUser({required this.id, required this.name, this.imageUrl});

  final String id;
  final String name;
  final String? imageUrl;
}

abstract class MediaServerAuthenticator {
  const MediaServerAuthenticator();

  Future<ServerSession> signIn(
    UserCredentials credentials, {
    required String serverUrl,
  });

  Future<List<PublicUser>> publicUsers({required String serverUrl}) async =>
      const [];

  String? userImageUrl({required String serverUrl, required String userId}) =>
      null;
}
