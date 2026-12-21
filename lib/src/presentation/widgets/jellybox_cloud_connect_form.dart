import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:optional_features/jellybox_cloud.dart';
import 'package:jplayer/src/domain/providers/cloud_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class JellyboxCloudConnectForm extends ConsumerStatefulWidget {
  const JellyboxCloudConnectForm({
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    super.key,
  });

  final EdgeInsets padding;

  @override
  ConsumerState<JellyboxCloudConnectForm> createState() =>
      _JellyboxCloudConnectFormState();
}

class _JellyboxCloudConnectFormState
    extends ConsumerState<JellyboxCloudConnectForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  late final TextEditingController _address;
  var _submitting = false;
  var _otherLinks = const <ProfileLink>[];

  @override
  void initState() {
    super.initState();
    _address = TextEditingController(text: ref.read(conductorUrlProvider));
    unawaited(_loadOtherLinks());
  }

  Future<void> _loadOtherLinks() async {
    final links = await ref.read(cloudProvider.notifier).otherProfileLinks();
    if (mounted) setState(() => _otherLinks = links);
  }

  Future<void> _continueAs(ProfileLink link) async {
    if (_submitting) return;
    setState(() => _submitting = true);
    await ref.read(cloudProvider.notifier).continueAs(link);
    if (!mounted) return;
    if (ref.read(cloudProvider).account != null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _submitting = false);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _submitting = true);

    if (kDebugMode) ref.read(conductorUrlProvider.notifier).url = _address.text;

    final connected = await ref
        .read(cloudProvider.notifier)
        .signIn(
          address: kDebugMode ? _address.text : ref.read(conductorUrlProvider),
          email: _email.text,
          password: _password.text,
        );
    if (!mounted) return;
    if (connected) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _submitting = false);
  }

  Future<void> _forgotPassword() async {
    final cloud = Uri.parse(
      kDebugMode ? _address.text : ref.read(conductorUrlProvider),
    );
    await launchUrl(
      cloud.replace(
        path: '/users/reset-password',
        queryParameters: {if (_email.text.isNotEmpty) 'email': _email.text},
      ),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _disconnect() async {
    await ref.read(cloudProvider.notifier).signOut();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final state = ref.watch(cloudProvider);
    final account = state.account;

    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const ModalFormHeader('Jellybox Cloud'),
          const SizedBox(height: 8),

          if (account != null && !_submitting) ...[
            Text(
              S.of(context).connectedAs(account.email),
              style: TextStyle(color: muted),
            ),
            if (_connectionError(ref) case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                S.of(context).currentOnlineDevices(
                  ref
                      .watch(cloudProvider)
                      .devices
                      .where((d) => d.isOnline)
                      .length,
                ),
                style: TextStyle(color: muted),
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => unawaited(_disconnect()),
                style: ModalFormActions.buttonStyle(context),
                child: Text(S.of(context).disconnect),
              ),
            ),
          ] else ...[
            Text(
              S.of(context).cloudSignInIntro,
              style: TextStyle(fontSize: 14, color: muted),
            ),
            const SizedBox(height: 16),
            Text(
              S.of(context).cloudConnectNote,
              style: TextStyle(fontSize: 14, color: muted),
            ),
            const SizedBox(height: 16),
            for (final link in _otherLinks) ...[
              OutlinedButton(
                onPressed: _submitting
                    ? null
                    : () => unawaited(_continueAs(link)),
                child: Text(S.of(context).continueAs(link.account.email)),
              ),
              const SizedBox(height: 8),
            ],
            if (_otherLinks.isNotEmpty) const SizedBox(height: 8),
            if (kDebugMode) ...[
              LabeledTextField(
                controller: _address,
                label: 'Server',
                placeholder: '192.168.1.10:4010',
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 8),
            ],
            LabeledTextField(
              controller: _email,
              label: S.of(context).email,
              keyboardType: TextInputType.emailAddress,
              autofocus: true,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 8),
            LabeledTextField(
              controller: _password,
              label: S.of(context).password,
              obscureText: true,
              textInputAction: TextInputAction.done,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => unawaited(_forgotPassword()),
                style: ModalFormActions.buttonStyle(context),
                child: Text(S.of(context).forgotPassword),
              ),
            ),
            if (state.error case final error?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  error,
                  style: TextStyle(
                    fontSize: 13,
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            ModalFormActions(
              submitLabel: S.of(context).connect,
              onSubmit: () => unawaited(_submit()),
              busy: _submitting,
            ),
          ],
        ],
      ),
    );
  }

  String? _connectionError(WidgetRef ref) {
    final conductor = ref.watch(cloudProvider);
    if (conductor.status != ConductorStatus.error) return null;
    return conductor.error ?? S.current.connectionProblem;
  }
}
