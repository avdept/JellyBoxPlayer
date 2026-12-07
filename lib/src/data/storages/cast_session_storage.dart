import 'package:shared_preferences/shared_preferences.dart';

class CastSession {
  const CastSession({
    required this.udn,
    required this.location,
    required this.name,
  });

  final String udn;
  final Uri location;
  final String name;
}

class CastSessionStorage {
  static const _udnKey = 'cast_udn';
  static const _locationKey = 'cast_location';
  static const _nameKey = 'cast_name';

  static const List<String> _keys = [_udnKey, _locationKey, _nameKey];

  String _scoped(String key, String serverId, String userId) =>
      '$key.$serverId.$userId';

  Future<void> save({
    required String serverId,
    required String userId,
    required CastSession session,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      String key(String name) => _scoped(name, serverId, userId);
      await Future.wait([
        prefs.setString(key(_locationKey), '${session.location}'),
        prefs.setString(key(_nameKey), session.name),
      ]);
      await prefs.setString(key(_udnKey), session.udn);
    } on Object {
      // ignore
    }
  }

  Future<CastSession?> load(
    String serverId,
    String userId, {
    bool adoptLegacy = true,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (adoptLegacy) await _adoptLegacy(prefs, serverId, userId);
      String key(String name) => _scoped(name, serverId, userId);
      final udn = prefs.getString(key(_udnKey));
      final location = Uri.tryParse(prefs.getString(key(_locationKey)) ?? '');
      final name = prefs.getString(key(_nameKey));
      if (udn == null || name == null) return null;
      if (location == null || !location.hasScheme) return null;
      return CastSession(udn: udn, location: location, name: name);
    } on Object {
      return null;
    }
  }

  Future<void> clear(String serverId, String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        for (final key in _keys) prefs.remove(_scoped(key, serverId, userId)),
      ]);
    } on Object {
      return;
    }
  }

  Future<void> clearLegacy(String serverId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await Future.wait([
        for (final key in _keys) prefs.remove('$key.$serverId'),
      ]);
    } on Object {
      return;
    }
  }

  Future<void> _adoptLegacy(
    SharedPreferences prefs,
    String serverId,
    String userId,
  ) async {
    if (prefs.containsKey(_scoped(_udnKey, serverId, userId))) return;
    final udn = prefs.getString('$_udnKey.$serverId');
    if (udn == null) return;
    for (final key in const [_locationKey, _nameKey]) {
      final value = prefs.getString('$key.$serverId');
      if (value != null) {
        await prefs.setString(_scoped(key, serverId, userId), value);
      }
    }
    await prefs.setString(_scoped(_udnKey, serverId, userId), udn);
    await clearLegacy(serverId);
  }
}
