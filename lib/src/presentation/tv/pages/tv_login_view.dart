import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jplayer/src/presentation/pages/login_page.dart';
import 'package:jplayer/src/presentation/tv/tv_tokens.dart';
import 'package:jplayer/src/presentation/tv/widgets/widgets.dart';
import 'package:jplayer/src/presentation/widgets/login_logo.dart';
import 'package:jplayer/src/presentation/widgets/sign_in_method_selector.dart';

class TvLoginView extends StatelessWidget {
  const TvLoginView({required this.state, super.key});

  final LoginPageState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 40),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LoginLogo(
                    serverType: state.resolvedServerType,
                    productName: state.serverProductName,
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Sign in to your music server',
                    style: TvTokens.title,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    state.step == LoginStep.server
                        ? 'Enter your server address with the remote, or '
                              'pick a server found on your network.'
                        : state.quickConnectAvailable
                        ? 'Quick Connect lets you approve this TV from a '
                              'phone or computer where you are already signed '
                              'in, so you do not have to type a password with '
                              'the remote.'
                        : 'Enter your account details with the remote.',
                    style: TvTokens.body.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 60),
            SizedBox(
              width: 380,
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: switch (state.step) {
                      LoginStep.server => _serverStep(context),
                      LoginStep.credentials => _credentialsStep(context),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _serverStep(BuildContext context) => [
    _serverField(context),
    ?_error(context),
    const SizedBox(height: 24),
    TvButton(
      label: LoginPageState.continueLabel,
      primary: true,
      busy: state.continuing,
      onSelect: () => unawaited(state.continueToSignIn()),
    ),
  ];

  List<Widget> _credentialsStep(BuildContext context) {
    final methods = state.signInMethods;
    final method = state.signInMethod;
    return [
      _serverHeader(context),
      if (state.apiChoices.length > 1) ...[
        const SizedBox(height: 14),
        Row(
          spacing: 12,
          children: [
            for (final choice in state.apiChoices)
              Expanded(
                child: TvButton(
                  label: '${choice.serverType.label} API',
                  primary: choice.serverUrl == state.selectedApiUrl,
                  onSelect: () => state.selectApi(choice),
                ),
              ),
          ],
        ),
      ],
      if (methods.length > 1) ...[
        const SizedBox(height: 14),
        Row(
          spacing: 12,
          children: [
            for (final option in methods)
              Expanded(
                child: TvButton(
                  label: option.label,
                  primary: option == method,
                  onSelect: () => state.selectSignInMethod(option),
                ),
              ),
          ],
        ),
      ],
      const SizedBox(height: 14),
      ...switch (method) {
        SignInMethod.password => [
          TvTextField(
            label: 'Login',
            controller: state.loginController,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
            autofocus: true,
          ),
          const SizedBox(height: 14),
          TvTextField(
            label: 'Password',
            controller: state.passwordController,
            obscureText: true,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => state.submit(),
          ),
        ],
        SignInMethod.apiKey => [
          TvTextField(
            label: 'API key',
            controller: state.apiKeyController,
            obscureText: true,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            autofocus: true,
            onSubmitted: (_) => state.submit(),
          ),
        ],
        SignInMethod.quickConnect => [
          Text(
            LoginPageState.quickConnectHint,
            style: TvTokens.body.copyWith(color: Colors.white70),
          ),
        ],
      },
      ?_error(context),
      const SizedBox(height: 24),
      TvButton(
        label: method == SignInMethod.quickConnect
            ? LoginPageState.getCodeLabel
            : 'Sign in',
        icon: method == SignInMethod.quickConnect
            ? Icons.phonelink_rounded
            : null,
        primary: true,
        busy: state.submitting,
        onSelect: state.submit,
      ),
    ];
  }

  Widget? _error(BuildContext context) {
    final error = state.error;
    if (error == null) return null;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(
        error,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }

  Widget _serverHeader(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state.serverDisplayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
            ),
            Text(
              state.serverAddress,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TvTokens.caption,
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      TvButton(
        label: LoginPageState.changeServerLabel,
        onSelect: state.backToServer,
      ),
    ],
  );

  Widget _serverField(BuildContext context) {
    final server = state.selectedServer;
    if (server == null) {
      return TvTextField(
        label: 'Server URL',
        controller: state.serverUrlController,
        focusNode: state.serverUrlFocusNode,
        keyboardType: TextInputType.url,
        textInputAction: TextInputAction.next,
        autofocus: true,
        suffix: state.serverResolved
            ? Icon(
                Icons.check_circle,
                color: Theme.of(context).colorScheme.secondary,
                size: 22,
              )
            : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Server',
          style: TextStyle(fontSize: 13, color: Colors.white70),
        ),
        const SizedBox(height: 6),
        TvFocusable(
          onSelect: state.editSelectedServer,
          autofocus: true,
          scrollOnFocus: false,
          debugLabel: 'server:${server.name}',
          builder: (context, focused) => AnimatedContainer(
            duration: TvTokens.focusDuration,
            curve: TvTokens.focusCurve,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: focused ? 0.16 : 0.08),
              borderRadius: TvTokens.cardRadius,
              border: Border.all(
                color: focused ? TvTokens.focusRing : Colors.transparent,
                width: 2,
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.dns_outlined, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        server.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15),
                      ),
                      Text(
                        server.serverUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TvTokens.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text('Edit', style: TvTokens.caption),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
