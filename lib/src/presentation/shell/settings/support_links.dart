import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:jplayer/generated/l10n.dart';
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

String get supportIntro => S.current.supportIntro;

const _email = 'jellybox@prodigytech.dev';

bool get _canShareFiles => Platform.isAndroid || Platform.isIOS;

Uri _emailUri() {
  final build = appInfo.buildNumber;
  final version = build.isEmpty
      ? appInfo.version
      : '${appInfo.version} ($build)';
  final subject = Uri.encodeComponent(S.current.supportEmailSubject);
  final body = Uri.encodeComponent('\n\n${S.current.appVersionLabel(version)}');
  return Uri.parse('mailto:$_email?subject=$subject&body=$body');
}

Future<void> _launch(Uri uri) =>
    launchUrl(uri, mode: LaunchMode.externalApplication);

bool get donationsAllowed => !Platform.isAndroid || kSideloadBuild;

Future<void> openBuyMeACoffee() =>
    _launch(Uri.parse('https://www.buymeacoffee.com/avdept'));

Future<void> openGithubSponsors() =>
    _launch(Uri.parse('https://github.com/sponsors/avdept'));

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
    notify(S.current.noLogYet);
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
      subject: S.current.jellyboxLogSubject,
      sharePositionOrigin: origin,
    ),
  );
}

List<SupportLink> supportLinks() => [
  SupportLink(
    id: SupportLinkId.email,
    title: S.current.emailMe,
    subtitle: _email,
    open: (context, notify) => _launch(_emailUri()),
  ),
  SupportLink(
    id: SupportLinkId.log,
    title: _canShareFiles ? S.current.sendAppLog : S.current.showAppLog,
    subtitle: S.current.appLogSubtitle,
    open: _sendLog,
  ),
  SupportLink(
    id: SupportLinkId.discord,
    title: S.current.joinDiscord,
    subtitle: S.current.joinDiscordSubtitle,
    open: (context, notify) =>
        _launch(Uri.parse('https://discord.gg/vttezPMvKh')),
  ),
  SupportLink(
    id: SupportLinkId.github,
    title: S.current.createGithubIssue,
    subtitle: S.current.createGithubIssueSubtitle,
    open: (context, notify) =>
        _launch(Uri.parse('https://github.com/avdept/JellyBoxPlayer/issues')),
  ),
  if (donationsAllowed)
    SupportLink(
      id: SupportLinkId.donate,
      title: S.current.donate,
      subtitle: S.current.donateSubtitle,
      open: (context, notify) => openBuyMeACoffee(),
    ),
];

String appVersionLabel() {
  final build = appInfo.buildNumber;
  return build.isEmpty
      ? S.current.versionLabel(appInfo.version)
      : S.current.versionBuildLabel(appInfo.version, build);
}
