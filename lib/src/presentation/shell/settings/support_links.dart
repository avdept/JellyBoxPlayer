import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:jplayer/main.dart';
import 'package:jplayer/src/config/constants.dart';
import 'package:jplayer/src/core/diagnostics/device_log.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

enum SupportLinkId { email, log, discord, github, donate }

class SupportLink {
  const SupportLink({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.open,
  });

  final SupportLinkId id;
  final String title;
  final String subtitle;
  final Future<void> Function(
    BuildContext context,
    void Function(String message) notify,
  )
  open;
}

const supportIntro =
    'Questions, problems or ideas? Get in touch. Please try to report as much '
    'details as possible - that will help me to identify issue and help you '
    'with resolving it.';

const _email = 'jellybox@prodigytech.dev';

bool get _canShareFiles => Platform.isAndroid || Platform.isIOS;

Uri _emailUri() {
  final build = appInfo.buildNumber;
  final version = build.isEmpty
      ? appInfo.version
      : '${appInfo.version} ($build)';
  final subject = Uri.encodeComponent('JellyBox support');
  final body = Uri.encodeComponent('\n\nApp version: $version');
  return Uri.parse('mailto:$_email?subject=$subject&body=$body');
}

Future<void> _launch(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

Future<void> _sendLog(
  BuildContext context,
  void Function(String message) notify,
) async {
  final log = DeviceLog.current;
  if (log == null) return;
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
  final files = await log.files();
  if (files.isEmpty) {
    notify('There is no log yet');
    return;
  }
  if (!_canShareFiles) {
    await launchUrl(Uri.directory((await log.directory).path));
    return;
  }
  await SharePlus.instance.share(
    ShareParams(
      files: [
        for (final file in files) XFile(file.path, mimeType: 'text/plain'),
      ],
      subject: 'JellyBox log',
      sharePositionOrigin: origin,
    ),
  );
}

List<SupportLink> supportLinks() => [
  SupportLink(
    id: SupportLinkId.email,
    title: 'Email me',
    subtitle: _email,
    open: (context, notify) => _launch(_emailUri()),
  ),
  SupportLink(
    id: SupportLinkId.log,
    title: _canShareFiles ? 'Send the app log' : 'Show the app log',
    subtitle:
        'A record of playback, connections and errors from '
        'the last days. Attach it when reporting a problem. '
        'It contains your server addresses and song titles.',
    open: _sendLog,
  ),
  SupportLink(
    id: SupportLinkId.discord,
    title: 'Join Discord',
    subtitle: 'Chat with the me (Alex, the developer) and other users',
    open: (context, notify) =>
        _launch(Uri.parse('https://discord.gg/vttezPMvKh')),
  ),
  SupportLink(
    id: SupportLinkId.github,
    title: 'Create a GitHub issue',
    subtitle: 'Report a bug or request a feature',
    open: (context, notify) =>
        _launch(Uri.parse('https://github.com/avdept/JellyBoxPlayer/issues')),
  ),
  if (!Platform.isAndroid || kSideloadBuild)
    SupportLink(
      id: SupportLinkId.donate,
      title: 'Donate',
      subtitle:
          'This will help me to buy new devices to develop '
          'for and test on',
      open: (context, notify) =>
          _launch(Uri.parse('https://www.buymeacoffee.com/avdept')),
    ),
];

String appVersionLabel() {
  final build = appInfo.buildNumber;
  return build.isEmpty
      ? 'Version ${appInfo.version}'
      : 'Version ${appInfo.version} ($build)';
}
