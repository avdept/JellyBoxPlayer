import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/lidarr_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

class LidarrConnectForm extends ConsumerStatefulWidget {
  const LidarrConnectForm({
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    this.onConnected,
    super.key,
  });

  const LidarrConnectForm.embedded({required this.onConnected, super.key})
    : padding = EdgeInsets.zero;

  final EdgeInsets padding;
  final VoidCallback? onConnected;

  bool get embedded => onConnected != null;

  @override
  ConsumerState<LidarrConnectForm> createState() => _LidarrConnectFormState();
}

class _LidarrConnectFormState extends ConsumerState<LidarrConnectForm> {
  late final _urlController = TextEditingController(
    text: ref.read(lidarrAccountProvider).url,
  );
  final _apiKeyController = TextEditingController();
  String? _error;
  var _submitting = false;

  @override
  void dispose() {
    _urlController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    final connected = await ref
        .read(lidarrAccountProvider.notifier)
        .connect(_urlController.text, _apiKeyController.text);
    if (!mounted) return;
    if (connected) {
      if (widget.onConnected case final onConnected?) {
        onConnected();
      } else {
        Navigator.of(context).pop();
      }
      return;
    }
    setState(() {
      _submitting = false;
      _error = ref.read(lidarrAccountProvider).error;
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
          if (!widget.embedded) ...[
            ModalFormHeader(S.of(context).connectService('Lidarr')),
            const SizedBox(height: 8),
          ],
          Text(
            S.of(context).lidarrApiKeyNote,
            style: TextStyle(
              fontSize: 14,
              color: theme.colorScheme.onPrimary.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _urlController,
            label: S.of(context).serverAddress,
            placeholder: 'http://lidarr.home:8686',
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            autofocus: !widget.embedded,
          ),
          const SizedBox(height: 12),
          LabeledTextField(
            controller: _apiKeyController,
            label: S.of(context).apiKey,
            placeholder: S.of(context).apiKey,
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
          const SizedBox(height: 16),
          ModalFormActions(
            submitLabel: S.of(context).connect,
            onSubmit: () => unawaited(_submit()),
            busy: _submitting,
          ),
        ],
      ),
    );
  }
}
