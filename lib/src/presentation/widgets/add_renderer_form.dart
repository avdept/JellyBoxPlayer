import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
    SnackBar(content: Text('Added $names. Pick it from the cast menu.')),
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
      setState(() => _error = 'Enter an IP address or a URL.');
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
        _error =
            'No DLNA device answered at ${address.host}. Check the address, '
            'or enter the full URL of its description file.';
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
          const ModalFormHeader('Add DLNA device'),
          const SizedBox(height: 8),
          Text(
            'Enter the IP address of the device. If it is not found, enter '
            'the full URL of its description file instead.',
            style: TextStyle(fontSize: 14, color: muted),
          ),
          const SizedBox(height: 16),
          LabeledTextField(
            controller: _address,
            label: 'Address',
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
            submitLabel: 'Add',
            busy: _busy,
            onSubmit: _submit,
          ),
        ],
      ),
    );
  }
}
