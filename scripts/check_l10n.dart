// Verifies that every localisation in the workspace is complete: each
// non-English ARB file must define exactly the keys of its English
// template, and the ICU arguments they use must match. Generated output is
// not committed, so this check guards the source of truth rather than the
// artefacts.
//
//   dart run scripts/check_l10n.dart
import 'dart:convert';
import 'dart:io';

void main() {
  final arbDirs =
      Directory.current
          .listSync(recursive: true, followLinks: false)
          .whereType<Directory>()
          .where((d) => d.path.endsWith('${Platform.pathSeparator}l10n'))
          .where((d) => !_inside(d.path, 'build'))
          .where((d) => !_inside(d.path, '.dart_tool'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  var problems = 0;
  var checked = 0;
  for (final dir in arbDirs) {
    final arbs = dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.arb'))
        .toList();
    final template = arbs.where((f) => f.path.endsWith('_en.arb')).toList();
    if (template.length != 1) {
      stderr.writeln('${_relative(dir.path)}: expected one *_en.arb template');
      problems++;
      continue;
    }
    final english = _entries(template.single);
    for (final arb in arbs) {
      if (arb == template.single) continue;
      checked++;
      final other = _entries(arb);
      final englishKeys = english.keys.toSet();
      final otherKeys = other.keys.toSet();
      for (final key in englishKeys.difference(otherKeys)) {
        stderr.writeln('${_relative(arb.path)}: missing "$key"');
        problems++;
      }
      for (final key in otherKeys.difference(englishKeys)) {
        stderr.writeln('${_relative(arb.path)}: unexpected "$key"');
        problems++;
      }
      for (final key in englishKeys.intersection(otherKeys)) {
        final a = _arguments(english[key]!);
        final b = _arguments(other[key]!);
        if (a.length != b.length || !a.containsAll(b)) {
          stderr.writeln(
            '${_relative(arb.path)}: arguments of "$key" differ '
            '(${a.join(', ')} vs ${b.join(', ')})',
          );
          problems++;
        }
      }
    }
  }

  if (problems > 0) {
    stderr.writeln('$problems localisation problem(s) found.');
    exitCode = 1;
    return;
  }
  stdout.writeln(
    'Localisation check passed for $checked translation file(s) '
    'in ${arbDirs.length} package(s).',
  );
}

/// Message keys (no metadata) mapped to their text.
Map<String, String> _entries(File arb) {
  final json = jsonDecode(arb.readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final entry in json.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

/// ICU argument names: `{name}` or `{name, plural, ...}`. Literal text inside
/// a plural or select case (`=1{one item}`) is not an argument.
Set<String> _arguments(String message) => RegExp(
  r'\{(\w+)(?=[,}])',
).allMatches(message).map((m) => m.group(1)!).toSet();

bool _inside(String path, String folder) =>
    path.contains('${Platform.pathSeparator}$folder${Platform.pathSeparator}');

String _relative(String path) =>
    path.replaceFirst('${Directory.current.path}${Platform.pathSeparator}', '');
