import 'dart:async';

import 'package:faker_dart/faker_dart.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jplayer/generated/l10n.dart';
import 'package:jplayer/src/data/backend/quick_connect.dart';
import 'package:jplayer/src/data/backend/server_discovery_protocol.dart';
import 'package:jplayer/src/data/params/params.dart';
import 'package:jplayer/src/data/providers/providers.dart';
import 'package:jplayer/src/data/services/server_discovery_service.dart';
import 'package:jplayer/src/data/services/server_probe_service.dart';
import 'package:jplayer/src/domain/providers/discovered_servers_provider.dart';
import 'package:jplayer/src/domain/providers/server_probe_provider.dart';
import 'package:jplayer/src/presentation/pages/login_page.dart';
import 'package:jplayer/src/presentation/widgets/widgets.dart';
import 'package:jplayer/src/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';

import '../../app_wrapper.dart';
import '../../provider_container.dart';

class MockAuthNotifier extends AsyncNotifier<bool?>
    with Mock
    implements AuthNotifier {}

class MockServerProbeService extends Mock implements ServerProbeService {}

class MockServerDiscoveryService extends Mock
    implements ServerDiscoveryService {}

class FakeUserCredentials extends Fake implements UserCredentials {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthNotifier mockAuthNotifier;
  late MockServerProbeService mockProbeService;
  late MockServerDiscoveryService mockDiscoveryService;

  final faker = Faker.instance;

  Widget getWidgetUT({Widget home = const LoginPage()}) => createTestApp(
    providerContainer: createProviderContainer(
      overrides: [
        authProvider.overrideWith(() => mockAuthNotifier),
        serverProbeServiceProvider.overrideWithValue(mockProbeService),
        serverDiscoveryServiceProvider.overrideWithValue(mockDiscoveryService),
      ],
    ),
    home: home,
  );

  ServerIdentity discoveryResult(
    String serverUrl, {
    ServerType serverType = ServerType.jellyfin,
    String serverName = 'Living Room',
    bool quickConnect = false,
  }) => ServerIdentity(
    serverUrl: serverUrl,
    serverType: serverType,
    serverId: 'server-id',
    name: serverName,
    version: '10.9.11',
    quickConnect: quickConnect,
  );

  void announcesServers(List<ServerAnnouncement> announcements) {
    when(
      () => mockDiscoveryService.discover(),
    ).thenAnswer((_) => Stream.fromIterable(announcements));
  }

  StreamController<ServerAnnouncement> announcesSlowly() {
    final controller = StreamController<ServerAnnouncement>();
    addTearDown(() => controller.close().ignore());
    when(
      () => mockDiscoveryService.discover(),
    ).thenAnswer((_) => controller.stream);
    return controller;
  }

  void findsServerAt(
    String url, {
    String name = 'Living Room',
    ServerType type = ServerType.jellyfin,
    bool quickConnect = false,
  }) {
    when(() => mockProbeService.discover(url)).thenAnswer(
      (_) async => discoveryResult(
        url,
        serverType: type,
        serverName: name,
        quickConnect: quickConnect,
      ),
    );
  }

  ServerAnnouncement announcement({
    required String address,
    ServerType serverType = ServerType.jellyfin,
  }) => ServerAnnouncement(
    id: address,
    address: address,
    serverType: serverType,
    name: 'Announced',
  );

  String serverUrlFieldText(WidgetTester widgetTester) => widgetTester
      .widget<EditableText>(find.byType(EditableText).first)
      .controller
      .text;

  Future<void> enterServerUrlAndUnfocus(
    WidgetTester widgetTester,
    String url,
  ) async {
    await widgetTester.enterText(
      find.widgetWithText(LabeledTextField, 'Server URL'),
      url,
    );
    await widgetTester.pump();
    FocusManager.instance.primaryFocus?.unfocus();
    await widgetTester.pumpAndSettle();
  }

  Future<void> tapButton(WidgetTester widgetTester, String label) async {
    final button = find.widgetWithText(ShadowedButton, label);
    await widgetTester.ensureVisible(button);
    await widgetTester.pumpAndSettle();
    await widgetTester.tap(button);
    await widgetTester.pumpAndSettle();
  }

  Future<void> continueToSignIn(WidgetTester widgetTester) =>
      tapButton(widgetTester, LoginPageState.continueLabel);

  Future<void> signIn(WidgetTester widgetTester) =>
      tapButton(widgetTester, 'Sign in');

  Future<void> pickMethod(WidgetTester widgetTester, String label) async {
    await widgetTester.tap(
      find.descendant(
        of: find.byType(SignInMethodSelector),
        matching: find.text(label),
      ),
    );
    await widgetTester.pumpAndSettle();
  }

  Future<void> enterLogin(WidgetTester widgetTester, String login) =>
      widgetTester.enterText(
        find.widgetWithText(LabeledTextField, 'Login'),
        login,
      );

  setUpAll(() {
    registerFallbackValue(FakeUserCredentials());
    registerFallbackValue(ServerType.subsonic);
  });

  setUp(() {
    mockAuthNotifier = MockAuthNotifier();
    mockProbeService = MockServerProbeService();
    mockDiscoveryService = MockServerDiscoveryService();
    announcesServers(const []);
    when(mockAuthNotifier.build).thenAnswer((_) async => true);
    when(
      () => mockAuthNotifier.login(any(), serverType: any(named: 'serverType')),
    ).thenAnswer((_) async => null);
    when(() => mockProbeService.discover(any())).thenAnswer((_) async => null);
  });

  group('LoginPage', () {
    testWidgets(
      '- starts by asking only for the server',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        expect(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(ShadowedButton, LoginPageState.continueLabel),
          findsOneWidget,
        );
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsNothing);
        expect(
          find.widgetWithText(LabeledTextField, 'Password'),
          findsNothing,
        );
      },
    );

    testWidgets(
      '- asks for login and password once the server is found',
      (widgetTester) async {
        findsServerAt('http://jelly.local');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);

        expect(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          findsNothing,
        );
        expect(find.text('Living Room'), findsOneWidget);
        expect(find.text('http://jelly.local'), findsOneWidget);
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsOneWidget);
        expect(
          find.widgetWithText(LabeledTextField, 'Password'),
          findsOneWidget,
        );
        expect(find.byType(SignInMethodSelector), findsNothing);
      },
    );

    testWidgets(
      '- change server goes back to the address step',
      (widgetTester) async {
        findsServerAt('http://jelly.local');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);
        await widgetTester.tap(find.text(LoginPageState.changeServerLabel));
        await widgetTester.pumpAndSettle();

        expect(find.widgetWithText(LabeledTextField, 'Login'), findsNothing);
        expect(serverUrlFieldText(widgetTester), 'http://jelly.local');
      },
    );

    testWidgets(
      '- can log in with user credentials',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        final credentials = UserCredentials(
          username: faker.internet.email(),
          pw: faker.hacker.noun(),
          serverUrl: faker.internet.url(),
        );
        findsServerAt(credentials.serverUrl);
        await enterServerUrlAndUnfocus(widgetTester, credentials.serverUrl);
        await continueToSignIn(widgetTester);
        await enterLogin(widgetTester, credentials.username);
        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'Password'),
          credentials.pw,
        );
        await signIn(widgetTester);
        verify(
          () => mockAuthNotifier.login(
            credentials,
            serverType: any(named: 'serverType'),
          ),
        ).called(1);
      },
    );

    testWidgets(
      '- adding a profile starts with its server and name filled in',
      (widgetTester) async {
        findsServerAt('http://jelly.local', quickConnect: true);
        when(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer((_) async => 'Wrong password');

        await widgetTester.pumpWidget(
          getWidgetUT(
            home: const LoginPage(
              addingServer: true,
              serverUrl: 'http://jelly.local',
              userName: 'ben',
            ),
          ),
        );
        await widgetTester.pumpAndSettle();
        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'Password'),
          'pw',
        );
        final signInFinder = find.widgetWithText(ShadowedButton, 'Sign in');
        await widgetTester.ensureVisible(signInFinder);
        await widgetTester.tap(signInFinder);
        await widgetTester.pumpAndSettle();

        verifyNever(() => mockDiscoveryService.discover());
        verify(
          () => mockAuthNotifier.login(
            const UserCredentials(
              username: 'ben',
              pw: 'pw',
              serverUrl: 'http://jelly.local',
            ),
            serverType: ServerType.jellyfin,
          ),
        ).called(1);
        expect(find.text('Quick Connect'), findsOneWidget);
      },
    );

    testWidgets(
      '- shows the discovered server when the url field loses focus',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => discoveryResult('http://jelly.local'),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');

        verify(() => mockProbeService.discover('http://jelly.local')).called(1);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
      },
    );

    testWidgets(
      '- marks the logo with the type of server that was discovered',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => discoveryResult(
            'http://emby.local:8096',
            serverType: ServerType.emby,
          ),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://emby.local:8096');

        expect(
          widgetTester.widget<LoginLogo>(find.byType(LoginLogo)).serverType,
          ServerType.emby,
        );
      },
    );

    testWidgets(
      '- discovers a server entered without a scheme',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => discoveryResult('http://jelly.local:8096'),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'jelly.local:8096');

        verify(() => mockProbeService.discover('jelly.local:8096')).called(1);
        expect(find.byIcon(Icons.check_circle), findsOneWidget);
      },
    );

    testWidgets(
      '- signs in with the scheme discovery resolved',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => discoveryResult('https://jelly.example.com'),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'jelly.example.com');
        await continueToSignIn(widgetTester);
        await enterLogin(widgetTester, 'alex');
        await signIn(widgetTester);

        final credentials =
            verify(
                  () => mockAuthNotifier.login(
                    captureAny(),
                    serverType: any(named: 'serverType'),
                  ),
                ).captured.single
                as UserCredentials;
        expect(credentials.serverUrl, 'https://jelly.example.com');
      },
    );

    testWidgets(
      '- signs in with an API key when the server supports it',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => const ServerIdentity(
            serverUrl: 'https://music.example.com',
            serverType: ServerType.subsonic,
            apiKeyAuth: true,
          ),
        );
        when(
          () => mockAuthNotifier.loginWithApiKey(
            any(),
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer((_) async => null);

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'music.example.com');
        await continueToSignIn(widgetTester);
        await pickMethod(widgetTester, 'API key');
        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'API key'),
          ' k3y ',
        );
        await signIn(widgetTester);

        verify(
          () => mockAuthNotifier.loginWithApiKey(
            'https://music.example.com',
            'k3y',
            serverType: ServerType.subsonic,
          ),
        ).called(1);
        verifyNever(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        );
      },
    );

    testWidgets(
      '- offers the API key only while the Subsonic API is picked',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async =>
              const ServerIdentity(
                serverUrl: 'http://navi.local:4533',
                serverType: ServerType.subsonic,
                apiKeyAuth: true,
              ).withAlternateApis([
                const ServerIdentity(
                  serverUrl: 'http://navi.local:4533/jellyfin',
                  serverType: ServerType.jellyfin,
                ),
              ]),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'navi.local:4533');
        await continueToSignIn(widgetTester);
        await pickMethod(widgetTester, 'API key');
        expect(
          find.widgetWithText(LabeledTextField, 'API key'),
          findsOneWidget,
        );

        await widgetTester.tap(find.text('Jellyfin API'));
        await widgetTester.pumpAndSettle();

        expect(find.byType(SignInMethodSelector), findsNothing);
        expect(find.widgetWithText(LabeledTextField, 'API key'), findsNothing);
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsOneWidget);
      },
    );

    testWidgets(
      '- stays on the server step when no server answers',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'jelly.local:8096');
        await continueToSignIn(widgetTester);

        expect(find.text(LoginPageState.serverNotFoundError), findsOneWidget);
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsNothing);
        verifyNever(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        );
      },
    );

    testWidgets(
      '- continues once a probe still running finds the server',
      (widgetTester) async {
        final found = Completer<ServerIdentity?>();
        when(
          () => mockProbeService.discover('http://jelly.local'),
        ).thenAnswer((_) => found.future);

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          'http://jelly.local',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await widgetTester.pump();
        final continueButton = find.widgetWithText(
          ShadowedButton,
          LoginPageState.continueLabel,
        );
        await widgetTester.ensureVisible(continueButton);
        await widgetTester.tap(continueButton);
        await widgetTester.pump();
        found.complete(discoveryResult('http://jelly.local'));
        await widgetTester.pumpAndSettle();

        verify(() => mockProbeService.discover('http://jelly.local')).called(1);
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsOneWidget);
      },
    );

    testWidgets(
      '- shows nothing when the server is not a Jellyfin server',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://nope.local');

        verify(() => mockProbeService.discover('http://nope.local')).called(1);
        expect(find.byIcon(Icons.check_circle), findsNothing);
      },
    );

    testWidgets(
      '- clears the discovered server when the url is edited',
      (widgetTester) async {
        when(() => mockProbeService.discover(any())).thenAnswer(
          (_) async => discoveryResult('http://jelly.local'),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        expect(find.byIcon(Icons.check_circle), findsOneWidget);

        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          'http://jelly.local/other',
        );
        await widgetTester.pumpAndSettle();

        expect(find.byIcon(Icons.check_circle), findsNothing);
      },
    );

    testWidgets(
      '- shows the auto discovering placeholder while scanning',
      (widgetTester) async {
        announcesSlowly();

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);

        expect(
          find.text(ServerUrlField.discoveringPlaceholder),
          findsOneWidget,
        );
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
      },
    );

    testWidgets(
      '- drops discovery for good once the user types',
      (widgetTester) async {
        final discovery = announcesSlowly();
        findsServerAt('http://192.168.1.10:8096');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await widgetTester.enterText(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          'my.server',
        );
        await widgetTester.pump();

        expect(find.text(ServerUrlField.discoveringPlaceholder), findsNothing);
        expect(find.byType(CircularProgressIndicator), findsNothing);

        discovery.add(announcement(address: 'http://192.168.1.10:8096'));
        await widgetTester.pumpAndSettle();

        expect(find.text('Living Room'), findsNothing);
        expect(serverUrlFieldText(widgetTester), 'my.server');
      },
    );

    testWidgets(
      '- replaces the field with the server that was found',
      (widgetTester) async {
        announcesServers([announcement(address: 'http://192.168.1.10:8096')]);
        findsServerAt('http://192.168.1.10:8096');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();

        expect(find.text('Living Room'), findsOneWidget);
        expect(find.text('http://192.168.1.10:8096'), findsOneWidget);
        expect(find.byIcon(Icons.edit), findsOneWidget);
        expect(find.byIcon(Icons.keyboard_arrow_down), findsNothing);
      },
    );

    testWidgets(
      '- the pencil turns the found server into an editable field',
      (widgetTester) async {
        announcesServers([announcement(address: 'http://192.168.1.10:8096')]);
        findsServerAt('http://192.168.1.10:8096');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();
        await widgetTester.tap(find.byIcon(Icons.edit));
        await widgetTester.pumpAndSettle();

        expect(find.byIcon(Icons.edit), findsNothing);
        expect(
          find.widgetWithText(LabeledTextField, 'Server URL'),
          findsOneWidget,
        );
        expect(serverUrlFieldText(widgetTester), 'http://192.168.1.10:8096');
      },
    );

    testWidgets(
      '- offers a dropdown when more than one server is found',
      (widgetTester) async {
        announcesServers([
          announcement(address: 'http://192.168.1.10:8096'),
          announcement(address: 'http://192.168.1.11:8096'),
        ]);
        findsServerAt('http://192.168.1.10:8096');
        findsServerAt(
          'http://192.168.1.11:8096',
          name: 'Basement',
          type: ServerType.emby,
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();

        expect(find.byIcon(Icons.keyboard_arrow_down), findsOneWidget);
        expect(find.text('Basement'), findsNothing);

        await widgetTester.tap(find.text('Living Room'));
        await widgetTester.pumpAndSettle();
        expect(find.text('Basement'), findsOneWidget);

        await widgetTester.tap(find.text('Basement'));
        await widgetTester.pumpAndSettle();

        expect(find.text('Basement'), findsOneWidget);
        expect(find.text('http://192.168.1.11:8096'), findsOneWidget);
        expect(find.widgetWithText(LabeledTextField, 'Login'), findsOneWidget);
      },
    );

    testWidgets(
      '- keeps the spinner while more servers may still arrive',
      (widgetTester) async {
        final discovery = announcesSlowly();
        findsServerAt('http://192.168.1.10:8096');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        discovery.add(announcement(address: 'http://192.168.1.10:8096'));
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 50));

        expect(find.text('Living Room'), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);

        await discovery.close();
        await widgetTester.pump(const Duration(milliseconds: 100));

        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets(
      '- squares off the bottom of the field while the dropdown is open',
      (widgetTester) async {
        announcesServers([
          announcement(address: 'http://192.168.1.10:8096'),
          announcement(address: 'http://192.168.1.11:8096'),
        ]);
        findsServerAt('http://192.168.1.10:8096');
        findsServerAt('http://192.168.1.11:8096', name: 'Basement');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();

        BorderRadius surfaceRadius() =>
            widgetTester
                    .widget<Material>(find.byKey(ServerUrlField.surfaceKey))
                    .borderRadius!
                as BorderRadius;

        expect(surfaceRadius().bottomLeft.x, ServerUrlField.radius);

        await widgetTester.tap(find.text('Living Room'));
        await widgetTester.pumpAndSettle();

        expect(surfaceRadius().bottomLeft.x, 0);
        expect(surfaceRadius().topLeft.x, ServerUrlField.radius);

        await widgetTester.tapAt(const Offset(4, 4));
        await widgetTester.pumpAndSettle();

        expect(surfaceRadius().bottomLeft.x, ServerUrlField.radius);
      },
    );

    testWidgets(
      '- keeps the spinner square',
      (widgetTester) async {
        announcesSlowly();

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);

        final size = widgetTester.getSize(
          find.byType(CircularProgressIndicator),
        );
        expect(size.width, size.height);
      },
    );

    testWidgets(
      '- highlights the dropdown row under the pointer',
      (widgetTester) async {
        announcesServers([
          announcement(address: 'http://192.168.1.10:8096'),
          announcement(address: 'http://192.168.1.11:8096'),
        ]);
        findsServerAt('http://192.168.1.10:8096');
        findsServerAt('http://192.168.1.11:8096', name: 'Basement');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();
        await widgetTester.tap(find.text('Living Room'));
        await widgetTester.pumpAndSettle();

        Color? rowColor() => widgetTester
            .widget<Container>(
              find
                  .ancestor(
                    of: find.text('Basement'),
                    matching: find.byType(Container),
                  )
                  .first,
            )
            .color;

        expect(rowColor(), Colors.transparent);

        final pointer = await widgetTester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await pointer.addPointer(location: Offset.zero);
        addTearDown(pointer.removePointer);
        await pointer.moveTo(widgetTester.getCenter(find.text('Basement')));
        await widgetTester.pumpAndSettle();

        expect(rowColor(), isNot(Colors.transparent));
      },
    );

    testWidgets(
      '- opens the dropdown at the full width of the field',
      (widgetTester) async {
        announcesServers([
          announcement(address: 'http://192.168.1.10:8096'),
          announcement(address: 'http://192.168.1.11:8096'),
        ]);
        findsServerAt('http://192.168.1.10:8096');
        findsServerAt('http://192.168.1.11:8096', name: 'Basement');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();
        final fieldWidth = widgetTester
            .getSize(find.byType(ServerUrlField))
            .width;

        await widgetTester.tap(find.text('Living Room'));
        await widgetTester.pumpAndSettle();

        final itemWidth = widgetTester
            .getSize(find.byType(PopupMenuItem<DiscoveredServer>).first)
            .width;
        expect(itemWidth, fieldWidth);
      },
    );

    testWidgets(
      '- signs in with the server picked on the network',
      (widgetTester) async {
        when(
          () => mockAuthNotifier.login(any(), serverType: ServerType.emby),
        ).thenAnswer((_) async => null);
        announcesServers([
          announcement(
            address: 'http://192.168.1.11:8096',
            serverType: ServerType.emby,
          ),
        ]);
        when(
          () => mockProbeService.discover('http://192.168.1.11:8096'),
        ).thenAnswer(
          (_) async => discoveryResult(
            'http://192.168.1.11:8096/emby',
            serverType: ServerType.emby,
          ),
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();
        await continueToSignIn(widgetTester);
        await enterLogin(widgetTester, 'alex');
        await signIn(widgetTester);

        final credentials =
            verify(
                  () => mockAuthNotifier.login(
                    captureAny(),
                    serverType: ServerType.emby,
                  ),
                ).captured.single
                as UserCredentials;
        expect(credentials.serverUrl, 'http://192.168.1.11:8096/emby');
      },
    );

    testWidgets(
      '- shows the error returned by the login attempt',
      (widgetTester) async {
        findsServerAt('http://jelly.local');
        when(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer(
          (_) async => AuthNotifier.invalidCredentialsError,
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);
        await enterLogin(widgetTester, 'alex');
        await signIn(widgetTester);

        expect(
          find.text(AuthNotifier.invalidCredentialsError),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '- asks for an address before continuing',
      (widgetTester) async {
        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await continueToSignIn(widgetTester);

        expect(
          find.text(LoginPageState.serverAddressRequiredError),
          findsOneWidget,
        );
        verifyNever(() => mockProbeService.discover(any()));
      },
    );

    testWidgets(
      '- requires a login',
      (widgetTester) async {
        findsServerAt('http://jelly.local');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);
        await signIn(widgetTester);

        expect(find.text('Server URL and login are required'), findsOneWidget);
        verifyNever(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        );
      },
    );

    testWidgets(
      '- clears a previous error on the next attempt',
      (widgetTester) async {
        findsServerAt('http://jelly.local');
        when(
          () => mockAuthNotifier.login(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer(
          (_) async => AuthNotifier.serverUnreachableError,
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await continueToSignIn(widgetTester);
        expect(
          find.text(LoginPageState.serverAddressRequiredError),
          findsOneWidget,
        );

        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);
        expect(
          find.text(LoginPageState.serverAddressRequiredError),
          findsNothing,
        );

        await enterLogin(widgetTester, 'alex');
        await signIn(widgetTester);

        expect(
          find.text(AuthNotifier.serverUnreachableError),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      '- hides the code sign in when the server does not offer it',
      (widgetTester) async {
        findsServerAt('http://jelly.local');

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);

        expect(find.text('Quick Connect'), findsNothing);
      },
    );

    testWidgets(
      '- offers the code sign in once the server is known to support it',
      (widgetTester) async {
        findsServerAt('http://jelly.local', quickConnect: true);

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        expect(find.text('Quick Connect'), findsNothing);

        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);

        expect(find.text('Quick Connect'), findsOneWidget);
      },
    );

    testWidgets(
      '- offers Quick Connect for a server found on the network',
      (widgetTester) async {
        announcesServers([announcement(address: 'http://192.168.1.10:8096')]);
        findsServerAt('http://192.168.1.10:8096', quickConnect: true);

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pumpAndSettle();
        expect(find.text('Quick Connect'), findsNothing);

        await continueToSignIn(widgetTester);

        expect(find.text('Living Room'), findsOneWidget);
        expect(find.text('Quick Connect'), findsOneWidget);
      },
    );

    testWidgets(
      '- shows the code and cancels the request when dismissed',
      (widgetTester) async {
        findsServerAt('http://jelly.local', quickConnect: true);
        when(
          () => mockAuthNotifier.beginQuickConnect(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer(
          (_) async =>
              const QuickConnectRequest(code: '123456', secret: 'secret-1'),
        );
        final pending = Completer<String?>();
        addTearDown(() {
          if (!pending.isCompleted) pending.complete(null);
        });
        when(mockAuthNotifier.awaitQuickConnect).thenAnswer(
          (_) => pending.future,
        );

        await widgetTester.pumpWidget(getWidgetUT());
        await widgetTester.pump(Duration.zero);
        await enterServerUrlAndUnfocus(widgetTester, 'http://jelly.local');
        await continueToSignIn(widgetTester);
        await pickMethod(widgetTester, 'Quick Connect');

        final codeButton = find.widgetWithText(
          ShadowedButton,
          LoginPageState.getCodeLabel,
        );
        await widgetTester.ensureVisible(codeButton);
        await widgetTester.pump();
        await widgetTester.tap(codeButton);
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 300));

        expect(find.text('123456'), findsOneWidget);
        verify(
          () => mockAuthNotifier.beginQuickConnect(
            'http://jelly.local',
            serverType: ServerType.jellyfin,
          ),
        ).called(1);

        await widgetTester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 300));

        verify(mockAuthNotifier.cancelQuickConnect).called(1);
        expect(find.text('123456'), findsNothing);
      },
    );

    testWidgets(
      '- leaves the page once Quick Connect adds a server',
      (widgetTester) async {
        findsServerAt('http://jelly.local', quickConnect: true);
        when(
          () => mockAuthNotifier.beginQuickConnect(
            any(),
            serverType: any(named: 'serverType'),
          ),
        ).thenAnswer(
          (_) async =>
              const QuickConnectRequest(code: '123456', secret: 'secret-1'),
        );
        final approved = Completer<String?>();
        when(mockAuthNotifier.awaitQuickConnect).thenAnswer(
          (_) => approved.future,
        );
        final router = GoRouter(
          initialLocation: '/add',
          routes: [
            GoRoute(path: '/', builder: (_, _) => const Text('home')),
            GoRoute(
              path: '/add',
              builder: (_, _) => const LoginPage(
                addingServer: true,
                serverUrl: 'http://jelly.local',
              ),
            ),
          ],
        );
        addTearDown(router.dispose);

        await widgetTester.pumpWidget(
          UncontrolledProviderScope(
            container: createProviderContainer(
              overrides: [
                authProvider.overrideWith(() => mockAuthNotifier),
                serverProbeServiceProvider.overrideWithValue(mockProbeService),
                serverDiscoveryServiceProvider.overrideWithValue(
                  mockDiscoveryService,
                ),
              ],
            ),
            child: MaterialApp.router(
              localizationsDelegates: const [
                DefaultWidgetsLocalizations.delegate,
                DefaultMaterialLocalizations.delegate,
                DefaultCupertinoLocalizations.delegate,
                S.delegate,
              ],
              supportedLocales: S.delegate.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await widgetTester.pumpAndSettle();
        await pickMethod(widgetTester, 'Quick Connect');

        final codeButton = find.widgetWithText(
          ShadowedButton,
          LoginPageState.getCodeLabel,
        );
        await widgetTester.ensureVisible(codeButton);
        await widgetTester.pump();
        await widgetTester.tap(codeButton);
        await widgetTester.pump();
        await widgetTester.pump(const Duration(milliseconds: 300));
        expect(find.text('123456'), findsOneWidget);

        approved.complete(null);
        await widgetTester.pumpAndSettle();

        expect(find.text('home'), findsOneWidget);
        expect(find.byType(LoginPage), findsNothing);
      },
    );
  });
}
