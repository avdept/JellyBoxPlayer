import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/domain/providers/companion_import_provider.dart';
import 'package:jplayer/src/domain/providers/companion_provider.dart';
import 'package:jplayer/src/presentation/widgets/companion_import_panel.dart';
import 'package:jplayer/src/presentation/widgets/form_modal.dart';
import 'package:jplayer/src/presentation/widgets/hover_icon_button.dart';
import 'package:jplayer/src/presentation/widgets/labeled_text_field.dart';
import 'package:url_launcher/url_launcher.dart';

class CompanionSettings extends ConsumerWidget {
  const CompanionSettings({super.key});

  static final ButtonStyle buttonStyle = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(companionProvider);
    final notifier = ref.read(companionProvider.notifier);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);

    return switch (state.status) {
      CompanionStatus.loading => const SizedBox.shrink(),
      CompanionStatus.paired => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 4),
            child: Text(
              state.name.isEmpty
                  ? S.of(context).pairedWith(state.url)
                  : S.of(context).pairedWithNamed(state.name, state.url),
              style: TextStyle(color: muted),
            ),
          ),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => unawaited(
                  companionUsesDrop
                      ? showCompanionImport(context)
                      : pickAndSendToCompanion(context, ref),
                ),
                style: buttonStyle,
                icon: const Icon(Icons.upload_file),
                label: Text(
                  companionUsesDrop
                      ? S.of(context).import
                      : S.of(context).sendMusic,
                ),
              ),
              if (!companionUsesDrop)
                TextButton.icon(
                  onPressed: () => unawaited(showCompanionImport(context)),
                  style: buttonStyle,
                  icon: const Icon(Icons.list_alt),
                  label: Text(S.of(context).imports),
                ),
              TextButton.icon(
                onPressed: () => unawaited(openCompanionPage(state.url)),
                style: buttonStyle,
                icon: const Icon(Icons.open_in_new),
                label: Text(S.of(context).openCompanionPage),
              ),
              TextButton(
                onPressed: () => unawaited(notifier.unpair()),
                style: buttonStyle,
                child: Text(S.of(context).unpair),
              ),
            ],
          ),
        ],
      ),
      CompanionStatus.pairing => _PairingCode(state: state),
      CompanionStatus.unpaired || CompanionStatus.checking => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (state.error case final error?)
            Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                error,
                style: TextStyle(fontSize: 13, color: theme.colorScheme.error),
              ),
            ),
          TextButton.icon(
            onPressed: state.status == CompanionStatus.checking
                ? null
                : () => unawaited(showCompanionPairForm(context)),
            style: buttonStyle,
            icon: const Icon(Icons.link),
            label: Text(
              state.status == CompanionStatus.checking
                  ? S.of(context).connecting
                  : S.of(context).pairWithCompanion,
            ),
          ),
        ],
      ),
    };
  }
}

class CompanionIntro extends StatelessWidget {
  const CompanionIntro({super.key});

  static final Uri repository = Uri.parse(
    'https://github.com/JellyBoxPlayer/jellybox-companion',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = TextStyle(
      fontSize: 12,
      height: 1.3,
      color: theme.colorScheme.onPrimary.withValues(alpha: 0.5),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 12, top: 2, right: 12, bottom: 4),
      child: Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(text: '${S.of(context).companionIntro} '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => unawaited(
                    launchUrl(repository, mode: LaunchMode.externalApplication),
                  ),
                  child: Text(
                    S.of(context).readMoreOnGitHub,
                    style: style.copyWith(
                      color: theme.colorScheme.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showCompanionPairForm(BuildContext context) async {
  final container = ProviderScope.containerOf(context, listen: false);
  final open = container.read(companionPairDialogOpenProvider.notifier)
    ..state = true;
  try {
    await showFormModal<void>(
      context,
      width: 420,
      builder: (context) => const CompanionPairForm(),
    );
  } finally {
    open.state = false;
  }
}

Future<bool> showCompanionNotSetUp(BuildContext context) async {
  final setUp = await showFormModal<bool>(
    context,
    builder: (context) => const _CompanionNotSetUp(),
  );
  if (setUp != true || !context.mounted) return false;
  await showCompanionPairForm(context);
  return true;
}

class _CompanionNotSetUp extends StatelessWidget {
  const _CompanionNotSetUp();

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const ModalFormHeader('JellyBox Companion'),
        const SizedBox(height: 12),
        Text(
          S.of(context).companionNotSetUp,
          style: TextStyle(
            color: Theme.of(
              context,
            ).colorScheme.onPrimary.withValues(alpha: 0.7),
          ),
        ),
        const SizedBox(height: 20),
        ModalFormActions(
          submitLabel: S.of(context).setUp,
          onSubmit: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
}

Future<void> openCompanionPage(String url, {String path = ''}) async {
  final uri = Uri.tryParse('$url/$path');
  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class _PairingCode extends ConsumerWidget {
  const _PairingCode({required this.state});

  final CompanionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final code = state.pairing?.displayCode ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        spacing: 8,
        children: [
          Text(
            S.of(context).companionPairingCodeNote,
            textAlign: TextAlign.center,
            style: TextStyle(color: muted),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              SelectableText(
                code,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 4,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              _CopyCodeButton(code: state.pairing?.code ?? ''),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: () => unawaited(
                  openCompanionPage(
                    state.url,
                    path:
                        '#/settings/devices?code=${state.pairing?.code ?? ''}',
                  ),
                ),
                style: CompanionSettings.buttonStyle,
                icon: const Icon(Icons.open_in_new),
                label: Text(S.of(context).approveOnCompanion),
              ),
              TextButton(
                onPressed: ref.read(companionProvider.notifier).cancelPairing,
                style: CompanionSettings.buttonStyle,
                child: Text(S.of(context).cancel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CopyCodeButton extends StatefulWidget {
  const _CopyCodeButton({required this.code});

  final String code;

  @override
  State<_CopyCodeButton> createState() => _CopyCodeButtonState();
}

class _CopyCodeButtonState extends State<_CopyCodeButton> {
  var _copied = false;
  Timer? _reset;

  @override
  void dispose() {
    _reset?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.code));
    if (!mounted) return;
    setState(() => _copied = true);
    _reset?.cancel();
    _reset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HoverIconButton(
      onPressed: () => unawaited(_copy()),
      tooltip: _copied ? S.of(context).copied : S.of(context).copyCode,
      color: _copied
          ? theme.colorScheme.primary
          : theme.colorScheme.onPrimary.withValues(alpha: 0.6),
      hoverColor: _copied
          ? theme.colorScheme.primary
          : theme.colorScheme.onPrimary,
      iconSize: 20,
      icon: Icon(_copied ? Icons.check : Icons.copy),
    );
  }
}

class CompanionPairForm extends ConsumerStatefulWidget {
  const CompanionPairForm({super.key});

  @override
  ConsumerState<CompanionPairForm> createState() => _CompanionPairFormState();
}

class _CompanionPairFormState extends ConsumerState<CompanionPairForm> {
  late final _address = TextEditingController(
    text: ref.read(companionProvider).url,
  );
  Timer? _debounce;
  var _checkRun = 0;
  var _checking = false;
  CompanionCheck? _check;
  var _tried = false;

  @override
  void initState() {
    super.initState();
    if (_address.text.trim().isNotEmpty) _scheduleCheck(_address.text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _address.dispose();
    super.dispose();
  }

  void _scheduleCheck(String text) {
    _debounce?.cancel();
    final run = ++_checkRun;
    if (text.trim().isEmpty) {
      setState(() {
        _checking = false;
        _check = null;
      });
      return;
    }
    setState(() => _checking = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final result = await checkCompanion(text);
      if (!mounted || run != _checkRun) return;
      setState(() {
        _checking = false;
        _check = result;
      });
    });
  }

  void _pair(String address, {String name = ''}) {
    setState(() => _tried = true);
    unawaited(ref.read(companionProvider.notifier).pair(address, name: name));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(companionProvider);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ModalFormHeader(S.of(context).pairWithCompanion),
          const SizedBox(height: 12),
          if (ref.watch(pendingCompanionDropProvider) != null &&
              state.status != CompanionStatus.paired)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                S.of(context).importStartsAfterPairing,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          switch (state.status) {
            CompanionStatus.pairing => _PairingCode(state: state),
            CompanionStatus.paired => _paired(context, state),
            _ => _form(context, state),
          },
        ],
      ),
    );
  }

  Widget _paired(BuildContext context, CompanionState state) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(Icons.check_circle, color: theme.colorScheme.primary),
            Expanded(child: Text(S.of(context).pairedWith(state.label))),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: ModalFormActions.buttonStyle(context, primary: true),
            child: Text(S.of(context).done),
          ),
        ),
      ],
    );
  }

  Widget _form(BuildContext context, CompanionState state) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onPrimary.withValues(alpha: 0.7);
    final errorStyle = TextStyle(fontSize: 13, color: theme.colorScheme.error);
    final search = ref.watch(foundCompanionsProvider).valueOrNull;
    final list = search?.found ?? const [];
    final searching = search == null || !search.done;
    final connecting = state.status == CompanionStatus.checking;
    final check = _check;
    final reachable = !_checking && check is CompanionReachable;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in list)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(Icons.dns_outlined),
            title: Text(c.name.isEmpty ? c.address : c.name),
            subtitle: c.name.isEmpty
                ? null
                : Text(c.address, style: TextStyle(color: muted)),
            trailing: TextButton(
              onPressed: connecting
                  ? null
                  : () => _pair(c.address, name: c.name),
              style: ModalFormActions.buttonStyle(context, primary: true),
              child: Text(S.of(context).pair),
            ),
          ),
        if (searching)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              spacing: 10,
              children: [
                const SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                Text(
                  S.of(context).lookingOnYourNetwork,
                  style: TextStyle(color: muted),
                ),
              ],
            ),
          )
        else if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              S.of(context).noCompanionFound,
              style: TextStyle(color: muted),
            ),
          ),
        if (!searching)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => ref.invalidate(foundCompanionsProvider),
              style: CompanionSettings.buttonStyle,
              icon: const Icon(Icons.refresh),
              label: Text(S.of(context).searchAgain),
            ),
          ),
        const SizedBox(height: 12),
        LabeledTextField(
          controller: _address,
          label: S.of(context).address,
          placeholder: 'http://192.168.1.10:4550',
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          onChanged: _scheduleCheck,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: switch ((_checking, check)) {
            (true, _) => Row(
              spacing: 8,
              children: [
                const SizedBox.square(
                  dimension: 12,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                Text(
                  S.of(context).checking,
                  style: TextStyle(fontSize: 13, color: muted),
                ),
              ],
            ),
            (_, CompanionReachable()) => Row(
              spacing: 6,
              children: [
                Icon(
                  Icons.check_circle,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                Text(
                  S.of(context).availableToConnect,
                  style: const TextStyle(fontSize: 13),
                ),
              ],
            ),
            (_, CompanionUnreachable(:final message)) => Row(
              spacing: 6,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 16,
                  color: theme.colorScheme.error,
                ),
                Expanded(child: Text(message, style: errorStyle)),
              ],
            ),
            _ => const SizedBox.shrink(),
          },
        ),
        if (_tried && !connecting)
          if (state.error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(error, style: errorStyle),
            ),
        const SizedBox(height: 16),
        ModalFormActions(
          submitLabel: S.of(context).pair,
          busy: connecting,
          onSubmit: reachable ? () => _pair(check.url) : null,
        ),
      ],
    );
  }
}
