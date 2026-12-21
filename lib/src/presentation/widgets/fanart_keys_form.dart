import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/fanart/fanart_client.dart';
import 'package:jplayer/src/domain/providers/fanart_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class FanartKeysForm extends ConsumerStatefulWidget {
  const FanartKeysForm({
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    super.key,
  });

  final EdgeInsets padding;

  @override
  ConsumerState<FanartKeysForm> createState() => _FanartKeysFormState();
}

class _FanartKeysFormState extends ConsumerState<FanartKeysForm> {
  late final _apiKeyController = TextEditingController(
    text: ref.read(fanartAccountProvider).credentials.apiKey,
  );
  late final _clientKeyController = TextEditingController(
    text: ref.read(fanartAccountProvider).credentials.clientKey,
  );
  String? _error;
  var _submitting = false;

  @override
  void dispose() {
    _apiKeyController.dispose();
    _clientKeyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final saved = await ref
        .read(fanartAccountProvider.notifier)
        .useKeys(
          apiKey: _apiKeyController.text,
          clientKey: _clientKeyController.text,
        );
    if (!mounted) return;
    if (saved) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(fanartAccountProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(S.of(context).yourFanartKeys),
          const SizedBox(height: 8),
          Text(
            S.of(context).fanartKeysNote,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _apiKeyController,
            label: S.of(context).projectApiKey,
            placeholder: S.of(context).projectApiKey,
            autofocus: true,
            obscureText: true,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          LabeledTextField(
            controller: _clientKeyController,
            label: S.of(context).personalKey,
            placeholder: S.of(context).personalKey,
            obscureText: true,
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
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => unawaited(
                  launchUrl(
                    FanartClient.apiKeyUri,
                    mode: LaunchMode.externalApplication,
                  ),
                ),
                style: ModalFormActions.buttonStyle(context),
                child: Text(S.of(context).getKeysOnFanart),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ModalFormActions(
            submitLabel: S.of(context).save,
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}
