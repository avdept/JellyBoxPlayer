import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/domain/providers/current_user_provider.dart';
import 'package:jplayer/src/providers/base_url_provider.dart';

final hasSessionProvider = Provider<bool>((ref) {
  final userId = ref.watch(currentUserProvider)?.userId ?? '';
  final baseUrl = ref.watch(baseUrlProvider) ?? '';
  return userId.isNotEmpty && baseUrl.isNotEmpty;
});
