import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:jplayer/src/domain/models/account/server_account.dart';

export 'package:jplayer/src/domain/models/account/server_account.dart';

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
