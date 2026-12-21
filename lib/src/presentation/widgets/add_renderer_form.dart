import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/domain/providers/saved_renderers_provider.dart';
import 'package:jplayer/src/domain/providers/upnp_renderers_provider.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';

Future<void> addRendererByAddress(BuildContext context) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final added = await showFormModal<List<UpnpRenderer>>(
    context,
    builder: (context) => const AddRendererForm(),
  );
  if (added == null || added.isEmpty) return;
  final names = added.map((renderer) => renderer.name).join(', ');
  messenger?.showSnackBar(
    SnackBar(content: Text(S.current.addedRenderersSnack(names))),
  );
}

class AddRendererForm extends ConsumerStatefulWidget {
  const AddRendererForm({
    this.padding = const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    super.key,
  });

  final EdgeInsets padding;

  @override
  ConsumerState<AddRendererForm> createState() => _AddRendererFormState();
}

class _AddRendererFormState extends ConsumerState<AddRendererForm> {
  final _address = TextEditingController();
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final address = parseRendererAddress(_address.text);
    if (address == null) {
      setState(() => _error = S.of(context).enterIpOrUrl);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });

    final found = await ref.read(upnpControlPointProvider).findAt(address);
    if (!mounted) return;
    if (found.isEmpty) {
      setState(() {
        _busy = false;
        _error = S.of(context).noDlnaDeviceAnswered(address.host);
      });
      return;
    }

    ref.read(savedRenderersProvider.notifier).save(found);
    final renderers = ref.read(upnpRenderersProvider.notifier);
    found.forEach(renderers.adopt);
    Navigator.of(context).pop(found);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final error = _error;

    return SafeArea(
      top: false,
      minimum: widget.padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(S.of(context).addDlnaDevice),
          const SizedBox(height: 8),
          Text(
            S.of(context).addDlnaDeviceNote,
            style: TextStyle(fontSize: 14, color: muted),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _address,
            label: S.of(context).address,
            placeholder: '192.168.1.20',
            keyboardType: TextInputType.url,
            autofocus: true,
            textInputAction: TextInputAction.done,
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error,
              style: TextStyle(fontSize: 13, color: theme.colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          ModalFormActions(
            submitLabel: S.of(context).add,
            busy: _busy,
            onSubmit: _submit,
          ),
        ],
      ),
    );
  }
}
