import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/resources/resources.dart';
import 'package:jplayer/src/core/network/server_url.dart';
import 'package:jplayer/src/core/platform/tv_mode.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';
import 'package:jplayer/src/domain/providers/certificate_trust_provider.dart';
import 'package:jplayer/src/domain/providers/discovered_servers_provider.dart';
import 'package:jplayer/src/domain/providers/server_probe_provider.dart';
import 'package:jplayer/src/presentation/pages/settings/settings_controls.dart';
import 'package:jplayer/src/presentation/tv/pages/tv_login_view.dart';
import 'package:jplayer/src/presentation/utils/utils.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/accounts_provider.dart';
import 'package:jplayer/src/providers/auth_provider.dart';

enum LoginStep { server, credentials }

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({
    this.addingServer = false,
    this.serverUrl,
    this.userName,
    this.newProfile = false,
    super.key,
  });

  final bool addingServer;
  final String? serverUrl;
  final String? userName;
  final bool newProfile;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => LoginPageState();
}

class LoginPageState extends ConsumerState<LoginPage> {
  static String get continueLabel => S.current.continueLabel;
  static const changeServerLabel = 'Change server';
  static const getCodeLabel = 'Get a code';
  static const serverAddressRequiredError = 'Enter your server address';
  static const serverNotFoundError =
      'No Jellyfin, Emby or Subsonic server answered at this address.';
  static const quickConnectHint =
      'You will get a code to approve in an app where you are already '
      'signed in to this server.';

  String? error;
  final _serverUrlInputController = TextEditingController();
  final _emailInputController = TextEditingController();
  final _passwordInputController = TextEditingController();
  final _apiKeyInputController = TextEditingController();
  final _serverUrlFocusNode = FocusNode();

  String? _resolvedServerUrl;
  ServerType? _resolvedServerType;
  String? _resolvedProductName;
  String? _resolvedName;
  bool _resolvedQuickConnect = false;
  bool _resolvedApiKeyAuth = false;
  SignInMethod _signInMethod = SignInMethod.password;
  String? _probedInput;
  Future<void>? _probe;
  int _probeGeneration = 0;
  LoginStep _step = LoginStep.server;
  bool _continuing = false;
  List<ServerIdentity> _apiChoices = const [];

  ServerUrlFieldMode _mode = ServerUrlFieldMode.discovering;
  DiscoveredServer? _selectedServer;
  bool _manualEntry = false;
  bool _submitting = false;
  late final AuthNotifier _auth;

  TextEditingController get serverUrlController => _serverUrlInputController;
  TextEditingController get loginController => _emailInputController;
  TextEditingController get passwordController => _passwordInputController;
  TextEditingController get apiKeyController => _apiKeyInputController;
  FocusNode get serverUrlFocusNode => _serverUrlFocusNode;
  DiscoveredServer? get selectedServer => _selectedServer;
  bool get quickConnectAvailable => _resolvedQuickConnect;
  bool get apiKeyAuthAvailable => _resolvedApiKeyAuth;
  bool get usesApiKey => signInMethod == SignInMethod.apiKey;
  LoginStep get step => _step;
  bool get continuing => _continuing;
  bool get submitting => _submitting;
  String get serverAddress => _effectiveServerUrl;
  String get serverDisplayName =>
      _selectedServer?.name ??
      _resolvedName ??
      _resolvedServerType?.label ??
      _effectiveServerUrl;
  List<ServerIdentity> get apiChoices => _apiChoices;
  String? get selectedApiUrl => _resolvedServerUrl;

  List<SignInMethod> get signInMethods => [
    SignInMethod.password,
    if (_resolvedApiKeyAuth) SignInMethod.apiKey,
    if (_resolvedQuickConnect) SignInMethod.quickConnect,
  ];

  SignInMethod get signInMethod => signInMethods.contains(_signInMethod)
      ? _signInMethod
      : SignInMethod.password;
  bool get serverResolved => _resolvedServerType != null;
  ServerType? get resolvedServerType => _resolvedServerType;
  String? get serverProductName =>
      _apiChoices.firstOrNull?.productName ?? _resolvedProductName;

  void editSelectedServer() => _editSelectedServer();

  void selectApi(ServerIdentity identity) => _selectApi(identity);

  void pickServer(DiscoveredServer server) {
    _selectServer(server);
    _showCredentials();
  }

  Future<void> continueToSignIn() async {
    if (_continuing) return;
    if (_selectedServer != null) {
      _showCredentials();
      return;
    }
    final raw = _serverUrlInputController.text.trim();
    if (raw.isEmpty) {
      setState(() => error = serverAddressRequiredError);
      return;
    }
    setState(() {
      error = null;
      _continuing = true;
    });
    await _probeServer();
    if (!mounted) return;
    if (_resolvedServerType == null && await _trustProbedCertificate(raw)) {
      if (!mounted) return;
      await _reprobeServer();
      if (!mounted) return;
    }
    setState(() {
      _continuing = false;
      if (_resolvedServerType == null) error = serverNotFoundError;
    });
    if (_resolvedServerType != null) _showCredentials();
  }

  void backToServer() {
    setState(() {
      error = null;
      _submitting = false;
      _step = LoginStep.server;
    });
  }

  void _showCredentials() {
    setState(() {
      error = null;
      _step = LoginStep.credentials;
    });
  }

  Future<bool> _trustProbedCertificate(String raw) async {
    final host = Uri.tryParse(normalizeServerUrl(raw))?.host;
    if (host == null || host.isEmpty) return false;
    return _trustServerCertificate(host);
  }

  void submit() {
    if (_step == LoginStep.server) {
      unawaited(continueToSignIn());
      return;
    }
    if (_submitting) return;
    if (signInMethod == SignInMethod.quickConnect) {
      unawaited(signInWithQuickConnect());
      return;
    }
    unawaited(signIn());
  }

  void selectSignInMethod(SignInMethod method) {
    if (method == _signInMethod) return;
    setState(() {
      error = null;
      _signInMethod = method;
    });
  }

  @override
  void initState() {
    super.initState();
    _auth = ref.read(authProvider.notifier)..addsProfile = widget.newProfile;
    final serverUrl = widget.serverUrl;
    if (serverUrl != null) {
      _manualEntry = true;
      _mode = ServerUrlFieldMode.manual;
      _serverUrlInputController.text = serverUrl;
      _emailInputController.text = widget.userName ?? '';
    }
    _serverUrlFocusNode.addListener(_onServerUrlFocusChange);
    _serverUrlInputController.addListener(_onServerUrlChanged);
    if (serverUrl != null) {
      unawaited(continueToSignIn());
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(serverDiscoveryProvider.notifier).scan());
    });
    if (!widget.addingServer) unawaited(_prefillLastServer());
  }

  Future<void> _prefillLastServer() async {
    final url = await ref.read(lastServerUrlProvider.future);
    if (!mounted || url == null || url.isEmpty) return;
    if (_manualEntry || _serverUrlInputController.text.isNotEmpty) return;
    _serverUrlInputController.text = url;
    unawaited(_probeServer());
  }

  @override
  void dispose() {
    _auth.addsProfile = false;
    _serverUrlFocusNode
      ..removeListener(_onServerUrlFocusChange)
      ..dispose();
    _serverUrlInputController
      ..removeListener(_onServerUrlChanged)
      ..dispose();
    _emailInputController.dispose();
    _passwordInputController.dispose();
    _apiKeyInputController.dispose();
    super.dispose();
  }

  void _onServerUrlFocusChange() {
    if (!_serverUrlFocusNode.hasFocus) unawaited(_probeServer());
  }

  void _onServerUrlChanged() {
    final text = _serverUrlInputController.text.trim();
    if (!_manualEntry && text.isNotEmpty) _startManualEntry();
    if (_probedInput == null) return;
    if (text == _probedInput) return;
    _resetDiscoveredServer();
  }

  void _startManualEntry() {
    ref.read(serverDiscoveryProvider.notifier).cancel();
    _manualEntry = true;
    setState(() {
      _mode = ServerUrlFieldMode.manual;
      _selectedServer = null;
    });
  }

  void _onDiscoveryChanged(ServerDiscoveryState discovery) {
    if (_manualEntry) return;
    final candidate = discovery.servers.firstWhereOrNull(
      (server) => !widget.addingServer || !_isAdded(server.id),
    );
    if (candidate != null) {
      if (_selectedServer == null) _selectServer(candidate);
      return;
    }
    if (discovery.finished && _mode == ServerUrlFieldMode.discovering) {
      setState(() => _mode = ServerUrlFieldMode.manual);
    }
  }

  void _selectServer(DiscoveredServer server) {
    setState(() {
      error = null;
      _selectedServer = server;
      _mode = ServerUrlFieldMode.selected;
      _apiChoices = const [];
      _resolvedServerUrl = server.serverUrl;
      _resolvedServerType = server.serverType;
      _resolvedProductName = null;
      _resolvedName = server.name;
      _resolvedQuickConnect = server.quickConnect;
      _resolvedApiKeyAuth = false;
    });
  }

  void _selectApi(ServerIdentity identity) {
    setState(() {
      error = null;
      _applyIdentity(identity);
    });
  }

  void _applyIdentity(ServerIdentity? identity) {
    _resolvedServerUrl = identity?.serverUrl;
    _resolvedServerType = identity?.serverType;
    _resolvedProductName = identity?.productName;
    _resolvedName = identity?.name;
    _resolvedQuickConnect = identity?.quickConnect ?? false;
    _resolvedApiKeyAuth = identity?.apiKeyAuth ?? false;
  }

  void _editSelectedServer() {
    final server = _selectedServer;
    ref.read(serverDiscoveryProvider.notifier).cancel();
    _manualEntry = true;
    _probedInput = server?.serverUrl;
    if (server != null) _serverUrlInputController.text = server.serverUrl;
    setState(() {
      _selectedServer = null;
      _mode = ServerUrlFieldMode.manual;
    });
    _serverUrlFocusNode.requestFocus();
  }

  String get _effectiveServerUrl {
    final server = _selectedServer;
    if (server != null) return server.serverUrl;
    final raw = _serverUrlInputController.text.trim();
    if (raw.isEmpty) return '';
    return _resolvedServerUrl ?? normalizeServerUrl(raw);
  }

  Future<void> _probeServer() {
    final rawUrl = _serverUrlInputController.text.trim();
    if (rawUrl.isEmpty) {
      _resetDiscoveredServer();
      return Future.value();
    }
    if (rawUrl == _probedInput) return _probe ?? Future.value();
    return _probe = _runProbe(rawUrl);
  }

  Future<void> _runProbe(String rawUrl) async {
    final generation = ++_probeGeneration;
    _probedInput = rawUrl;
    if (_resolvedServerType != null) {
      setState(() {
        _apiChoices = const [];
        _applyIdentity(null);
      });
    }

    final result = await ref.read(serverProbeServiceProvider).discover(rawUrl);
    if (!mounted || generation != _probeGeneration) return;

    setState(() {
      _apiChoices = result == null || result.alternateApis.isEmpty
          ? const []
          : [result, ...result.alternateApis];
      _applyIdentity(result);
    });
  }

  void _resetDiscoveredServer() {
    _probeGeneration++;
    _probedInput = null;
    _probe = null;
    if (_resolvedServerType == null) return;
    setState(() {
      _apiChoices = const [];
      _applyIdentity(null);
    });
  }

  Future<void> signInWithQuickConnect() async {
    if (error != null) setState(() => error = null);

    final serverUrl = _effectiveServerUrl;
    if (serverUrl.isEmpty) {
      setState(() => error = S.current.serverUrlRequired);
      return;
    }

    final auth = ref.read(authProvider.notifier);
    final request = await auth.beginQuickConnect(
      serverUrl,
      serverType: _resolvedServerType,
    );
    if (!mounted) return;
    if (request == null) {
      setState(() => error = AuthNotifier.quickConnectUnavailableError);
      return;
    }

    final result = await showAdaptiveDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => QuickConnectDialog(code: request.code),
    );
    if (!mounted) return;
    if (result == null) {
      if (widget.addingServer) context.go('/');
      return;
    }
    if (result == AuthNotifier.quickConnectCancelled) return;
    setState(() => error = result);
  }

  Future<void> signIn({bool promptForCertificate = true}) async {
    if (usesApiKey) {
      await _signInWithApiKey(promptForCertificate: promptForCertificate);
      return;
    }
    setState(() {
      error = null;
      _submitting = true;
    });

    final credentials = UserCredentials(
      username: _emailInputController.text.trim(),
      pw: _passwordInputController.text.trim(),
      serverUrl: _effectiveServerUrl,
    );
    if (credentials.serverUrl.isEmpty || credentials.username.isEmpty) {
      setState(() {
        error = S.current.serverUrlAndLoginRequired;
        _submitting = false;
      });
      return;
    }

    final serverUri = Uri.tryParse(credentials.serverUrl);
    if (serverUri == null || !serverUri.isAbsolute || serverUri.host.isEmpty) {
      setState(() {
        error = S.current.serverUrlInvalid;
        _submitting = false;
      });
      return;
    }
    final resp = await ref
        .read(authProvider.notifier)
        .login(
          credentials,
          serverType: _resolvedServerType,
        );
    await _handleSignInResult(
      resp,
      host: serverUri.host,
      promptForCertificate: promptForCertificate,
    );
  }

  Future<void> _signInWithApiKey({required bool promptForCertificate}) async {
    final serverType = _resolvedServerType;
    final serverUrl = _effectiveServerUrl;
    final apiKey = _apiKeyInputController.text.trim();
    final serverUri = Uri.tryParse(serverUrl);
    if (serverType == null ||
        serverUri == null ||
        serverUri.host.isEmpty ||
        apiKey.isEmpty) {
      setState(() => error = 'Server URL and API key are required');
      return;
    }
    setState(() {
      error = null;
      _submitting = true;
    });
    final resp = await ref
        .read(authProvider.notifier)
        .loginWithApiKey(serverUrl, apiKey, serverType: serverType);
    await _handleSignInResult(
      resp,
      host: serverUri.host,
      promptForCertificate: promptForCertificate,
    );
  }

  Future<void> _handleSignInResult(
    String? resp, {
    required String host,
    required bool promptForCertificate,
  }) async {
    if (!mounted) return;
    if (resp == null) {
      if (widget.addingServer) context.go('/');
      return;
    }

    if (promptForCertificate && await _trustServerCertificate(host)) {
      if (!mounted) return;
      await _reprobeServer();
      if (!mounted) return;
      await signIn(promptForCertificate: false);
      return;
    }
    if (!mounted) return;

    setState(() {
      error = resp;
      _submitting = false;
    });
  }

  Future<bool> _trustServerCertificate(String host) async {
    final trust = ref.read(certificateTrustProvider);
    final certificate = trust.rejectedFor(host);
    if (certificate == null) return false;

    final confirmed = await showAppDialog<bool>(
      context,
      builder: (context) => CertificateTrustDialog(certificate: certificate),
    );
    if (confirmed ?? false) {
      await trust.trust(certificate);
      return true;
    }
    return false;
  }

  Future<void> _reprobeServer() async {
    _probedInput = null;
    _probe = null;
    await _probeServer();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(serverDiscoveryProvider, (_, next) => _onDiscoveryChanged(next));
    if (TvMode.isTv) return TvLoginView(state: this);
    return WindowResizeFrame(
      child: Scaffold(
        body: Stack(
          children: [
            _form(),
            if (showsDesktopTitleBar)
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: DesktopTitleBar(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _form() {
    return SafeArea(
      minimum: const EdgeInsets.symmetric(vertical: 36, horizontal: 48),
      child: Center(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                maxWidth: 440,
              ),
              child: IntrinsicHeight(
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (event) {
                    if (event is KeyDownEvent &&
                        event.logicalKey == LogicalKeyboardKey.enter) {
                      submit();
                    }
                  },
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      LoginLogo(
                        serverType: _resolvedServerType,
                        productName: serverProductName,
                      ),
                      const SizedBox(height: 63),
                      ...switch (_step) {
                        LoginStep.server => _serverStep(),
                        LoginStep.credentials => _credentialsStep(),
                      },
                      if (widget.addingServer) ...[
                        const SizedBox(height: 12),
                        UnderlineTextButton(
                          label: S.of(context).cancel,
                          onPressed: context.pop,
                        ),
                      ] else if (_step == LoginStep.server) ...[
                        ?_savedServers(),
                        const SizedBox(height: 40),
                        ColorThemePicker(
                          label: 'Pick your colors',
                          centered: true,
                          scrollable: DeviceType.fromScreenSize(
                            MediaQuery.sizeOf(context),
                          ).isMobile,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _serverStep() => [
    _serverURLField(),
    ?_errorBlock(),
    const SizedBox(height: 63),
    _continueButton(),
  ];

  List<Widget> _credentialsStep() {
    final methods = signInMethods;
    return [
      _serverHeader(),
      ?_apiSelector(),
      if (methods.length > 1) ...[
        const SizedBox(height: 16),
        SignInMethodSelector(
          methods: methods,
          selected: signInMethod,
          onSelect: selectSignInMethod,
        ),
      ],
      const SizedBox(height: 8),
      ...switch (signInMethod) {
        SignInMethod.password => [
          _loginField(),
          const SizedBox(height: 8),
          _passwordField(),
        ],
        SignInMethod.apiKey => [_apiKeyField()],
        SignInMethod.quickConnect => [_quickConnectHint()],
      },
      ?_errorBlock(),
      const SizedBox(height: 63),
      _signInButton(),
    ];
  }

  Widget? _errorBlock() {
    final message = error;
    if (message == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _errorText(message),
    );
  }

  Widget _serverHeader() {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                serverDisplayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.inter,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: onPrimary,
                ),
              ),
              Text(
                _effectiveServerUrl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.inter,
                  fontSize: 12,
                  color: onPrimary.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        UnderlineTextButton(label: changeServerLabel, onPressed: backToServer),
      ],
    );
  }

  bool _isAdded(String? serverId) => ref
      .read(accountsProvider)
      .any((account) => account.serverId == serverId && !account.needsReauth);

  Widget? _savedServers() {
    if (ref.watch(accountsProvider).isEmpty) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 32),
      child: ServerAccountList(
        removable: false,
        showAdd: false,
        onSelect: _useSavedServer,
      ),
    );
  }

  void _useSavedServer(ServerAccount account) {
    if (!account.needsReauth) {
      unawaited(ref.read(authProvider.notifier).switchTo(account.key));
      return;
    }
    _startManualEntry();
    _serverUrlInputController.text = account.url;
    _emailInputController.text = account.userName ?? '';
    _passwordInputController.clear();
    unawaited(continueToSignIn());
  }

  Widget _errorText(String message) => Text(
    message,
    textAlign: TextAlign.center,
    style: TextStyle(
      fontFamily: FontFamily.inter,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: Theme.of(context).colorScheme.error,
    ),
  );

  Widget _serverURLField() => ServerUrlField(
    mode: _mode,
    controller: _serverUrlInputController,
    focusNode: _serverUrlFocusNode,
    servers: ref.watch(serverDiscoveryProvider).servers,
    scanning: ref.watch(serverDiscoveryProvider).scanning,
    selected: _selectedServer,
    onEdit: _editSelectedServer,
    onSelect: pickServer,
    suffixIcon: _serverUrlSuffixIcon(),
  );

  Widget? _apiSelector() {
    if (_apiChoices.length < 2) return null;

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: ServerApiSelector(
        choices: _apiChoices,
        selectedUrl: _resolvedServerUrl,
        onSelect: _selectApi,
      ),
    );
  }

  Widget? _serverUrlSuffixIcon() => (_resolvedServerType != null)
      ? Icon(
          Icons.check_circle,
          color: Theme.of(context).colorScheme.secondary,
          size: 22,
        )
      : null;

  Widget _loginField() => LabeledTextField(
    label: S.of(context).login,
    keyboardType: TextInputType.text,
    controller: _emailInputController,
    textInputAction: TextInputAction.next,
  );

  Widget _passwordField() => LabeledTextField(
    label: S.of(context).password,
    controller: _passwordInputController,
    obscureText: true,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: TextInputAction.done,
  );

  Widget _apiKeyField() => LabeledTextField(
    label: 'API key',
    controller: _apiKeyInputController,
    obscureText: true,
    keyboardType: TextInputType.visiblePassword,
    textInputAction: TextInputAction.done,
  );

  Widget _quickConnectHint() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      quickConnectHint,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: FontFamily.inter,
        fontSize: 14,
        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.8),
      ),
    ),
  );

  Widget _continueButton() => ShadowedButton(
    onPressed: _continuing ? null : () => unawaited(continueToSignIn()),
    child: Text(
      continueLabel,
      style: const TextStyle(
        fontFamily: FontFamily.inter,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    ),
  );

  Widget _signInButton() => ShadowedButton(
    onPressed: _submitting ? null : submit,
    child: Text(
      signInMethod == SignInMethod.quickConnect
          ? getCodeLabel
          : S.of(context).signIn,
      style: const TextStyle(
        fontFamily: FontFamily.inter,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
    ),
  );
}
