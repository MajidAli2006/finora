import 'dart:convert';
import 'dart:io';

/// Reads JSON fixtures from a package's `assets/fixtures` directory in
/// plain Dart tests, where the asset bundle is unavailable.
///
/// [packageRoot] defaults to the current directory, which is the package
/// root when tests run through `flutter test` or melos.
final class FixtureLoader {
  const FixtureLoader({this.packageRoot = '.'});

  final String packageRoot;

  Future<Object?> loadJson(String name) async {
    final file = File('$packageRoot/assets/fixtures/$name');
    return jsonDecode(await file.readAsString());
  }

  Future<List<Map<String, Object?>>> loadList(String name) async {
    final json = await loadJson(name);
    if (json is! List<Object?>) {
      throw FormatException('Fixture $name is not a JSON array');
    }
    return json.cast<Map<String, Object?>>().toList(growable: false);
  }

  Future<Map<String, Object?>> loadObject(String name) async {
    final json = await loadJson(name);
    if (json is! Map<String, Object?>) {
      throw FormatException('Fixture $name is not a JSON object');
    }
    return json;
  }
}
