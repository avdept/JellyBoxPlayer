import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:jplayer/src/data/services/server_discovery_service.dart';

class FoundCompanion {
  const FoundCompanion({
    required this.id,
    required this.address,
    this.name = '',
    this.version = '',
  });

  final String id;
  final String address;
  final String name;
  final String version;
}

class CompanionDiscovery {
  const CompanionDiscovery({this.port = 7361});

  static const probe = 'who is JellyboxCompanion?';

  final int port;

  Stream<FoundCompanion> discover({
    Duration timeout = const Duration(seconds: 3),
  }) {
    final controller = StreamController<FoundCompanion>();
    final sockets = <RawDatagramSocket>[];
    final seen = <String>{};
    Timer? repeat;
    Timer? deadline;

    Future<void> close() async {
      repeat?.cancel();
      deadline?.cancel();
      for (final s in sockets) {
        s.close();
      }
      sockets.clear();
      if (!controller.isClosed) await controller.close();
    }

    Future<void> start() async {
      final targets = <InternetAddress>{
        ServerDiscoveryService.limitedBroadcast,
        for (final a in await _localAddresses()) ?directedBroadcastFor(a),
      };
      try {
        final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0)
          ..broadcastEnabled = true;
        sockets.add(socket);
        socket.listen((event) {
          if (event != RawSocketEvent.read) return;
          final datagram = socket.receive();
          if (datagram == null) return;
          final found = parse(datagram);
          if (found != null && seen.add(found.id) && !controller.isClosed) {
            controller.add(found);
          }
        }, onError: (Object _) {});
        void send() {
          for (final t in targets) {
            try {
              socket.send(utf8.encode(probe), t, port);
            } on Object {
              continue;
            }
          }
        }

        send();
        repeat = Timer.periodic(
          const Duration(milliseconds: 800),
          (_) => send(),
        );
        deadline = Timer(timeout, close);
      } on Object {
        await close();
      }
    }

    controller
      ..onListen = start
      ..onCancel = close;
    return controller.stream;
  }

  static Future<List<InternetAddress>> _localAddresses() async {
    try {
      final interfaces = await NetworkInterface.list(
        type: InternetAddressType.IPv4,
      );
      return [for (final i in interfaces) ...i.addresses];
    } on Object {
      return const [];
    }
  }

  static FoundCompanion? parse(Datagram datagram) {
    try {
      final json = jsonDecode(utf8.decode(datagram.data));
      if (json is! Map<String, dynamic>) return null;
      final id = json['Id'];
      final port = json['Port'];
      if (id is! String || id.isEmpty || port is! int) return null;
      final name = json['Name'];
      final version = json['Version'];
      return FoundCompanion(
        id: id,
        address: 'http://${datagram.address.address}:$port',
        name: name is String ? name : '',
        version: version is String ? version : '',
      );
    } on Object {
      return null;
    }
  }
}
