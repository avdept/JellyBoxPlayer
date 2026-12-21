import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/tv_button.dart';

class TvLinkDialog extends ConsumerStatefulWidget {
  const TvLinkDialog({super.key});

  static Future<bool> show(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => const TvLinkDialog(),
      ) ??
      false;

  @override
  ConsumerState<TvLinkDialog> createState() => _TvLinkDialogState();
}

class _TvLinkDialogState extends ConsumerState<TvLinkDialog> {
  String? _code;
  bool _failed = false;
  var _otherLinks = const <ProfileLink>[];

  @override
  void initState() {
    super.initState();
    unawaited(_start());
    unawaited(_loadOtherLinks());
  }

  Future<void> _loadOtherLinks() async {
    final links = await ref.read(cloudProvider.notifier).otherProfileLinks();
    if (mounted) setState(() => _otherLinks = links);
  }

  Future<void> _continueAs(ProfileLink link) async {
    final cloud = ref.read(cloudProvider.notifier)..cancelDeviceLink();
    await cloud.continueAs(link);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    ref.read(cloudProvider.notifier).cancelDeviceLink();
    super.dispose();
  }

  Future<void> _start() async {
    setState(() {
      _code = null;
      _failed = false;
    });
    final linked = await ref
        .read(cloudProvider.notifier)
        .linkDevice(
          address: ref.read(conductorUrlProvider),
          onCode: (start) {
            if (mounted) setState(() => _code = start.code);
          },
        );
    if (!mounted) return;
    if (linked) {
      Navigator.of(context).pop(true);
    } else {
      setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(cloudProvider.select((state) => state.error));
    final accent = Theme.of(context).colorScheme.primary;

    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.of(context).connectToJellyboxLink,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                S.of(context).tvLinkInstructions,
                style: TvTokens.body,
              ),
              const SizedBox(height: 20),
              Center(
                child: _failed
                    ? Text(
                        error ?? S.of(context).couldNotGetACode,
                        textAlign: TextAlign.center,
                        style: TvTokens.body,
                      )
                    : Text(
                        _code ?? '····-····',
                        style: TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 4,
                          color: _code == null ? Colors.white38 : accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
              ),
              const SizedBox(height: 8),
              if (!_failed)
                Center(
                  child: Text(
                    S.of(context).codeWorksFor10Minutes,
                    style: TvTokens.caption,
                  ),
                ),
              if (_otherLinks.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  S.of(context).orUseAccountOnThisTv,
                  style: TvTokens.caption,
                ),
                for (final link in _otherLinks) ...[
                  const SizedBox(height: 10),
                  TvButton(
                    label: S.of(context).continueAs(link.account.email),
                    icon: Icons.person_outline,
                    onSelect: () => unawaited(_continueAs(link)),
                  ),
                ],
              ],
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_failed) ...[
                    TvButton(
                      label: S.of(context).tryAgain,
                      icon: Icons.refresh,
                      primary: true,
                      autofocus: true,
                      onSelect: () => unawaited(_start()),
                    ),
                    const SizedBox(width: 10),
                  ],
                  TvButton(
                    label: S.of(context).cancel,
                    autofocus: !_failed,
                    onSelect: () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
