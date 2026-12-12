import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_client.dart';
import 'package:jplayer/src/core/listenbrainz/listenbrainz_service.dart';
import 'package:jplayer/src/domain/providers/listenbrainz_account_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class ListenBrainzConnectForm extends ConsumerStatefulWidget {
  const ListenBrainzConnectForm({
    this.service = ListenBrainzService.listenBrainz,
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    super.key,
  });

  static final Uri tokenPageUri = Uri.parse(
    'https://listenbrainz.org/settings/',
  );
  static final Uri rockskyKeysUri = Uri.parse('https://rocksky.app/apikeys');

  final ListenBrainzService service;
  final EdgeInsets padding;

  @override
  ConsumerState<ListenBrainzConnectForm> createState() =>
      _ListenBrainzConnectFormState();
}

class _ListenBrainzConnectFormState
    extends ConsumerState<ListenBrainzConnectForm> {
  late final StateNotifierProvider<
    ListenBrainzAccountNotifier,
    ListenBrainzAccount
  >
  _provider = listenBrainzAccountProviderFor(widget.service);
  final _tokenController = TextEditingController();
  late final _apiUrlController = TextEditingController(
    text: _serverAddress(ref.read(_provider).apiUrl),
  );
  String? _error;
  var _submitting = false;

  String _serverAddress(String apiUrl) {
    final path = widget.service.apiPath;
    return path.isNotEmpty && apiUrl.endsWith(path)
        ? apiUrl.substring(0, apiUrl.length - path.length)
        : apiUrl;
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _apiUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final connected = await ref
        .read(_provider.notifier)
        .connect(_tokenController.text, apiUrl: _apiUrlController.text);
    if (!mounted) return;
    if (connected) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(_provider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final service = widget.service;
    final tokenLabel = service == ListenBrainzService.listenBrainz
        ? 'User token'
        : 'API key';
    final (intro, urlLabel, tokenPage, tokenLink) = switch (service) {
      ListenBrainzService.listenBrainz => (
        'Paste the user token from your ListenBrainz settings.',
        'API URL',
        ListenBrainzConnectForm.tokenPageUri,
        'Get your token from listenbrainz.org',
      ),
      ListenBrainzService.koito => (
        'Create an API key in Koito under Settings → API Keys '
            'and paste it here.',
        'Server URL',
        null,
        null,
      ),
      ListenBrainzService.rocksky => (
        'Create an API key on rocksky.app under API Applications '
            'and paste it here.',
        'API URL',
        ListenBrainzConnectForm.rockskyKeysUri,
        'Create a key on rocksky.app',
      ),
    };
    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader('Connect ${service.name}'),
          const SizedBox(height: 8),
          Text(
            intro,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _apiUrlController,
            label: urlLabel,
            placeholder: service.defaultApiUrl ?? 'https://koito.example.com',
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          LabeledTextField(
            controller: _tokenController,
            label: tokenLabel,
            placeholder: tokenLabel,
            obscureText: true,
            autofocus: true,
            textInputAction: TextInputAction.done,
          ),
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                error,
                style: TextStyle(fontSize: 13, color: theme.colorScheme.error),
              ),
            ),
          ValueListenableBuilder(
            valueListenable: _apiUrlController,
            builder: (context, value, _) {
              if (tokenPage == null ||
                  tokenLink == null ||
                  ListenBrainzClient.normalizeApiUrl(value.text) !=
                      service.defaultApiUrl) {
                return const SizedBox.shrink();
              }
              return Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => unawaited(
                      launchUrl(
                        tokenPage,
                        mode: LaunchMode.externalApplication,
                      ),
                    ),
                    style: ModalFormActions.buttonStyle(context),
                    child: Text(tokenLink),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          ModalFormActions(
            submitLabel: 'Connect',
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}
