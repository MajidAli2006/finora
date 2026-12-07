import 'dart:convert';

import 'package:flutter/services.dart';

/// Reads a JSON fixture by file name. Mock data sources depend on this
/// instead of the asset bundle so they can be unit-tested without Flutter.
abstract interface class FixtureReader {
  Future<Object?> read(String name);
}

/// Reads fixtures from a package's `assets/fixtures` directory in the bundle.
final class AssetFixtureReader implements FixtureReader {
  const AssetFixtureReader({required this.package, this._bundle});

  final String package;
  final AssetBundle? _bundle;

  @override
  Future<Object?> read(String name) async {
    final raw = await (_bundle ?? rootBundle).loadString(
      'packages/$package/assets/fixtures/$name',
    );
    return jsonDecode(raw);
  }
}

/// In-memory fixtures for tests.
final class MapFixtureReader implements FixtureReader {
  const MapFixtureReader(this._fixtures);

  final Map<String, Object?> _fixtures;

  @override
  Future<Object?> read(String name) async {
    if (!_fixtures.containsKey(name)) {
      throw StateError('No fixture named "$name"');
    }
    return _fixtures[name];
  }
}
