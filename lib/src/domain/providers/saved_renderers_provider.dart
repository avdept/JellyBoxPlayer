import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jplayer/src/core/upnp/upnp_renderer.dart';
import 'package:jplayer/src/data/providers/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedRenderer {
  const SavedRenderer({
    required this.udn,
    required this.location,
    required this.name,
    this.model,
  });

  factory SavedRenderer.of(UpnpRenderer renderer) => SavedRenderer(
    udn: renderer.id,
    location: renderer.device.location,
    name: renderer.name,
    model: renderer.model,
  );

  static SavedRenderer? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final udn = json['udn'];
    final name = json['name'];
    final location = Uri.tryParse('${json['location']}');
    if (udn is! String || name is! String) return null;
    if (location == null || !location.hasScheme) return null;
    final model = json['model'];
    return SavedRenderer(
      udn: udn,
      location: location,
      name: name,
      model: model is String ? model : null,
    );
  }

  final String udn;
  final Uri location;
  final String name;
  final String? model;

  String get host => location.host;

  Map<String, Object?> toJson() => {
    'udn': udn,
    'location': '$location',
    'name': name,
    'model': ?model,
  };
}

class SavedRenderersNotifier extends StateNotifier<List<SavedRenderer>> {
  SavedRenderersNotifier(this._prefs) : super(_read(_prefs));

  static const _storageKey = 'saved_upnp_renderers';

  final SharedPreferences? _prefs;

  static List<SavedRenderer> _read(SharedPreferences? prefs) {
    final stored = prefs?.getString(_storageKey);
    if (stored == null) return const [];
    try {
      final decoded = jsonDecode(stored);
      if (decoded is! List) return const [];
      return [...decoded.map(SavedRenderer.fromJson).nonNulls];
    } on FormatException {
      return const [];
    }
  }

  bool contains(String udn) => state.any((saved) => saved.udn == udn);

  void save(Iterable<UpnpRenderer> renderers) {
    final updated = {for (final saved in state) saved.udn: saved};
    for (final renderer in renderers) {
      updated[renderer.id] = SavedRenderer.of(renderer);
    }
    _write(updated.values.toList());
  }

  void remove(String udn) =>
      _write([...state.where((saved) => saved.udn != udn)]);

  Future<List<UpnpRenderer>> reach(UpnpControlPoint controlPoint) async {
    final saved = state;
    final reached = await Future.wait(
      saved.map((entry) => controlPoint.locate(entry.location, entry.udn)),
    );
    final found = reached.nonNulls.toList();
    final moved = found.where((renderer) {
      final entry = saved.firstWhere((entry) => entry.udn == renderer.id);
      return entry.location != renderer.device.location ||
          entry.name != renderer.name;
    });
    if (moved.isNotEmpty && mounted) save(moved);
    return found;
  }

  void _write(List<SavedRenderer> renderers) {
    if (!mounted) return;
    state = renderers;
    final prefs = _prefs;
    if (prefs == null) return;
    if (renderers.isEmpty) {
      unawaited(prefs.remove(_storageKey));
    } else {
      unawaited(
        prefs.setString(
          _storageKey,
          jsonEncode([for (final renderer in renderers) renderer.toJson()]),
        ),
      );
    }
  }
}

final savedRenderersProvider =
    StateNotifierProvider<SavedRenderersNotifier, List<SavedRenderer>>(
      (ref) => SavedRenderersNotifier(
        ref.watch(sharedPreferencesProvider).valueOrNull,
      ),
    );
