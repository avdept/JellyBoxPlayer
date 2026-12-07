import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jplayer/src/data/backend/server_type.dart';
import 'package:jplayer/src/domain/models/models.dart';

typedef AccountKey = ({String serverId, String userId});

@immutable
class ServerAccount {
  const ServerAccount({
    required this.serverId,
    required this.serverType,
    required this.url,
    required this.userId,
    required this.token,
    this.userName,
    this.serverName,
    this.productName,
    this.remoteUrl,
    this.relayUrl,
    this.libraryId,
    this.libraryPath,
    this.libraryName,
    this.libraries = const [],
    this.needsReauth = false,
    this.profileId = '',
  });

  factory ServerAccount.fromJson(Map<String, dynamic> json) => ServerAccount(
    serverId: json['serverId'] as String,
    serverType:
        ServerType.values.asNameMap()[json['serverType']] ??
        ServerType.jellyfin,
    url: json['url'] as String,
    userId: json['userId'] as String,
    token: json['token'] as String,
    userName: json['userName'] as String?,
    serverName: json['serverName'] as String?,
    productName: json['productName'] as String?,
    remoteUrl: json['remoteUrl'] as String?,
    relayUrl: json['relayUrl'] as String?,
    libraryId: json['libraryId'] as String?,
    libraryPath: json['libraryPath'] as String?,
    libraryName: json['libraryName'] as String?,
    libraries: [
      for (final library in (json['libraries'] as List?) ?? const [])
        SavedLibrary.fromJson((library as Map).cast()),
    ],
    needsReauth: json['needsReauth'] as bool? ?? false,
    profileId: json['profileId'] as String? ?? '',
  );

  final String serverId;
  final ServerType serverType;
  final String url;
  final String userId;
  final String token;
  final String? userName;
  final String? serverName;
  final String? productName;
  final String? remoteUrl;
  final String? relayUrl;
  final String? libraryId;
  final String? libraryPath;
  final String? libraryName;
  final List<SavedLibrary> libraries;
  final bool needsReauth;
  final String profileId;

  AccountKey get key => (serverId: serverId, userId: userId);

  bool isFor(String? serverId, String? userId) =>
      this.serverId == serverId && this.userId == userId;

  String get displayName {
    final name = serverName;
    if (name != null && name.isNotEmpty) return name;
    final host = Uri.tryParse(url)?.host;
    return host == null || host.isEmpty ? url : host;
  }

  ServerAccount copyWith({
    String? url,
    String? userId,
    String? token,
    String? Function()? userName,
    String? Function()? serverName,
    String? Function()? productName,
    String? Function()? remoteUrl,
    String? Function()? relayUrl,
    String? Function()? libraryId,
    String? Function()? libraryPath,
    String? Function()? libraryName,
    List<SavedLibrary>? libraries,
    bool? needsReauth,
    String? profileId,
  }) => ServerAccount(
    serverId: serverId,
    serverType: serverType,
    url: url ?? this.url,
    userId: userId ?? this.userId,
    token: token ?? this.token,
    userName: userName == null ? this.userName : userName(),
    serverName: serverName == null ? this.serverName : serverName(),
    productName: productName == null ? this.productName : productName(),
    remoteUrl: remoteUrl == null ? this.remoteUrl : remoteUrl(),
    relayUrl: relayUrl == null ? this.relayUrl : relayUrl(),
    libraryId: libraryId == null ? this.libraryId : libraryId(),
    libraryPath: libraryPath == null ? this.libraryPath : libraryPath(),
    libraryName: libraryName == null ? this.libraryName : libraryName(),
    libraries: libraries ?? this.libraries,
    needsReauth: needsReauth ?? this.needsReauth,
    profileId: profileId ?? this.profileId,
  );

  Map<String, dynamic> toJson() => {
    'serverId': serverId,
    'serverType': serverType.name,
    'url': url,
    'userId': userId,
    'token': token,
    'userName': ?userName,
    'serverName': ?serverName,
    'productName': ?productName,
    'remoteUrl': ?remoteUrl,
    'relayUrl': ?relayUrl,
    'libraryId': ?libraryId,
    'libraryPath': ?libraryPath,
    'libraryName': ?libraryName,
    if (libraries.isNotEmpty)
      'libraries': [for (final library in libraries) library.toJson()],
    if (needsReauth) 'needsReauth': true,
    if (profileId.isNotEmpty) 'profileId': profileId,
  };

  @override
  bool operator ==(Object other) =>
      other is ServerAccount &&
      const DeepCollectionEquality().equals(other.toJson(), toJson());

  @override
  int get hashCode => const DeepCollectionEquality().hash(toJson());
}

@immutable
class SavedLibrary {
  const SavedLibrary({
    required this.id,
    required this.name,
    this.path,
    this.imageUrl,
    this.imageKey,
  });

  factory SavedLibrary.fromJson(Map<String, dynamic> json) => SavedLibrary(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    path: json['path'] as String?,
    imageUrl: json['imageUrl'] as String?,
    imageKey: json['imageKey'] as String?,
  );

  final String id;
  final String name;
  final String? path;
  final String? imageUrl;
  final String? imageKey;

  LibraryItem toItem() =>
      LibraryItem(id: id, name: name, path: path, kind: ItemKind.library);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'path': ?path,
    'imageUrl': ?imageUrl,
    'imageKey': ?imageKey,
  };

  @override
  bool operator ==(Object other) =>
      other is SavedLibrary &&
      const DeepCollectionEquality().equals(other.toJson(), toJson());

  @override
  int get hashCode => const DeepCollectionEquality().hash(toJson());
}

class AccountStore {
  AccountStore(this._storage);

  static const storageKey = 'accounts';

  final FlutterSecureStorage _storage;

  Future<List<ServerAccount>?> load() async {
    try {
      final raw = await _storage.read(key: storageKey);
      if (raw == null) return null;
      return (jsonDecode(raw) as List)
          .map((e) => ServerAccount.fromJson((e as Map).cast()))
          .toList();
    } on Object {
      return null;
    }
  }

  Future<void> save(List<ServerAccount> accounts) => _storage.write(
    key: storageKey,
    value: jsonEncode([for (final account in accounts) account.toJson()]),
  );
}

@immutable
class Profile {
  const Profile({required this.id, required this.name, this.lastAccount});

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    lastAccount: switch (json['last']) {
      {'serverId': final String serverId, 'userId': final String userId} => (
        serverId: serverId,
        userId: userId,
      ),
      _ => null,
    },
  );

  final String id;
  final String name;
  final AccountKey? lastAccount;

  Profile copyWith({String? name, AccountKey? lastAccount}) => Profile(
    id: id,
    name: name ?? this.name,
    lastAccount: lastAccount ?? this.lastAccount,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (lastAccount case final last?)
      'last': {'serverId': last.serverId, 'userId': last.userId},
  };

  @override
  bool operator ==(Object other) =>
      other is Profile &&
      other.id == id &&
      other.name == name &&
      other.lastAccount == lastAccount;

  @override
  int get hashCode => Object.hash(id, name, lastAccount);
}

class ProfileStore {
  ProfileStore(this._storage);

  static const storageKey = 'profiles';

  final FlutterSecureStorage _storage;

  Future<List<Profile>> load() async {
    try {
      final raw = await _storage.read(key: storageKey);
      if (raw == null) return const [];
      return [
        for (final entry in jsonDecode(raw) as List)
          Profile.fromJson((entry as Map).cast()),
      ];
    } on Object {
      return const [];
    }
  }

  Future<void> save(List<Profile> profiles) => _storage.write(
    key: storageKey,
    value: jsonEncode([for (final profile in profiles) profile.toJson()]),
  );
}
