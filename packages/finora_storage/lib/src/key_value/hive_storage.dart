import 'package:finora_storage/src/key_value/hive_key_value_store.dart';
import 'package:finora_storage/src/key_value/key_value_store.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// Owns Hive initialisation and box lifecycle for the app. One instance is
/// created by the composition root; packages receive the [KeyValueStore]s it
/// opens, never Hive itself.
final class HiveStorage {
  HiveStorage({this.subDirectory});

  /// Optional folder under the app's documents directory for Hive files.
  final String? subDirectory;
  final Map<String, Box<dynamic>> _boxes = {};
  bool _initialised = false;

  /// Safe to call more than once; Hive itself must only be initialised once.
  Future<void> initialise() async {
    if (_initialised) return;
    await Hive.initFlutter(subDirectory);
    _initialised = true;
  }

  Future<KeyValueStore> openStore(String name) async {
    if (!_initialised) {
      throw const StorageException('HiveStorage.initialise() was not called');
    }
    final existing = _boxes[name];
    if (existing != null && existing.isOpen) return HiveKeyValueStore(existing);
    final box = await guardHive(
      () => Hive.openBox<dynamic>(name),
      'open box "$name"',
    );
    _boxes[name] = box;
    return HiveKeyValueStore(box);
  }

  /// Deletes every box this instance opened. Used by "reset demo data" and
  /// as part of a full logout.
  Future<void> deleteAll() async {
    for (final entry in _boxes.entries) {
      if (entry.value.isOpen) await entry.value.deleteFromDisk();
    }
    _boxes.clear();
  }

  Future<void> close() async {
    for (final box in _boxes.values) {
      if (box.isOpen) await box.close();
    }
    _boxes.clear();
  }
}
