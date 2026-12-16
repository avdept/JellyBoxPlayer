import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/network/stream_proxy_isolate.dart';
import 'package:jplayer/src/domain/providers/certificate_trust_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';
import 'package:jplayer/src/providers/connectivity_provider.dart';
import 'package:jplayer/src/providers/server_addresses_provider.dart';

final streamProxyProvider = Provider<StreamProxyIsolate>((ref) {
  final proxy = StreamProxyIsolate(
    shouldProxy: proxyTrustedHttps,
    trust: ref.watch(certificateTrustProvider),
    endpoints: () => ref.read(connectivityProvider.notifier).liveEndpoints(),
    onEndpointSwitched: (url) =>
        ref.read(connectivityProvider.notifier).adopt(url),
  );
  ref
    ..listen(baseUrlProvider, (_, _) => proxy.publish())
    ..listen(serverAddressesProvider, (_, _) => proxy.publish())
    ..listen(connectivityProvider, (_, _) => proxy.publish())
    ..onDispose(proxy.close);
  return proxy;
});
