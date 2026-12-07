import 'package:jplayer/src/data/api/api.dart';
import 'package:jplayer/src/data/backend/mediabrowser_authenticator.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/data/params/params.dart';

class JellyfinAuthenticator extends MediaBrowserAuthenticator {
  const JellyfinAuthenticator(super.dio);

  @override
  String userImagePath(String userId) => '/UserImage?userId=$userId';

  @override
  Future<SignInResultDTO> authenticate(
    UserCredentials credentials, {
    required String serverUrl,
  }) async {
    final response = await JellyfinApi(
      dio,
      baseUrl: serverUrl,
    ).signIn(credentials: credentials);
    return response.data;
  }
}
