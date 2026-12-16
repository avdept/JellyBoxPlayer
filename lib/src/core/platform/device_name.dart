import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';

String continuityDeviceName() {
  if (kIsWeb) return 'Browser';
  if (Platform.isMacOS) return 'Mac';
  if (Platform.isIOS) return 'iPhone';
  if (Platform.isAndroid) return TvMode.isTv ? 'Android TV' : 'Android phone';
  if (Platform.isWindows) return 'Windows PC';
  if (Platform.isLinux) return 'Linux desktop';
  return 'JellyBox';
}
