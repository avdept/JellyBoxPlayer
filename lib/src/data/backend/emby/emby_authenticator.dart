import 'package:jplayer/src/data/api/api.dart';
import 'package:jplayer/src/data/backend/mediabrowser_authenticator.dart';
import 'package:jplayer/src/data/dto/dto.dart';
import 'package:jplayer/src/data/params/params.dart';

class EmbyAuthenticator extends MediaBrowserAuthenticator {
  const EmbyAuthenticator(super.dio);

  @override
  String userImagePath(String userId) => '/Users/$userId/Images/Primary';

  @override
  Future<SignInResultDTO> authenticate(
    UserCredentials credentials, {
    required String serverUrl,
  }) async {
    final response = await EmbyApi(
      dio,
      baseUrl: serverUrl,
    ).signIn(credentials: credentials);
    return response.data;
  }
}
