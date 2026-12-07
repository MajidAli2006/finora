// Prints line coverage per package from a merged LCOV file and, with
// `--check`, fails when a package is below its threshold.
//
//   dart run scripts/coverage_summary.dart coverage/lcov.info [--check]
//
// Records are parsed whole (SF .. end_of_record) so that excluding a file
// never detaches its line data from its name. The same file reported by
// several test isolates is merged line by line, keeping the highest hit
// count, which is how lcov itself combines runs.
//
// Thresholds are deliberate: domain and data code (the money maths, the
// repositories, the session rules) must be close to fully covered, while
// presentation code is covered by widget tests of the screens that matter
// rather than by chasing every decorative widget.
import 'dart:io';

const _thresholds = <String, double>{
  'packages/finora_core': 85,
  'packages/finora_networking': 85,
  'packages/finora_storage': 75,
  'packages/finora_security': 85,
  'packages/finora_analytics': 80,
  'packages/finora_feature_flags': 85,
  'packages/finora_design_system': 70,
  'packages/features/finora_authentication': 75,
  'packages/features/finora_accounts': 75,
  'packages/features/finora_transactions': 75,
  'packages/features/finora_spending_insights': 75,
  'packages/features/finora_savings_goals': 75,
  'packages/features/finora_notifications': 75,
  'packages/features/finora_settings': 75,
  'packages/features/finora_dashboard': 75,
  'apps/finora_app': 55,
};

/// Files that carry no logic of their own and would only inflate or deflate
/// the figures: generated localisations and each package's barrel file.
bool _excluded(String path) {
  if (path.contains('/l10n/generated/')) return true;
  final package = _packageOf(path);
  final name = package.substring(package.lastIndexOf('/') + 1);
  return path == '$package/lib/$name.dart';
}

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln('usage: coverage_summary.dart <lcov.info> [--check]');
    exitCode = 64;
    return;
  }
  final check = args.contains('--check');
  final lines = File(args.first).readAsLinesSync();

  // file -> line -> hits
  final files = <String, Map<int, int>>{};
  String? current;
  for (final line in lines) {
    if (line.startsWith('SF:')) {
      current = line.substring(3);
      files.putIfAbsent(current, () => <int, int>{});
    } else if (line.startsWith('DA:') && current != null) {
      final parts = line.substring(3).split(',');
      final number = int.parse(parts[0]);
      final hits = int.parse(parts[1]);
      final record = files[current]!;
      record[number] = (record[number] ?? 0) > hits ? record[number]! : hits;
    } else if (line == 'end_of_record') {
      current = null;
    }
  }

  final found = <String, int>{};
  final hit = <String, int>{};
  for (final entry in files.entries) {
    if (_excluded(entry.key)) continue;
    final package = _packageOf(entry.key);
    found[package] = (found[package] ?? 0) + entry.value.length;
    hit[package] =
        (hit[package] ?? 0) +
        entry.value.values.where((hits) => hits > 0).length;
  }

  var totalFound = 0;
  var totalHit = 0;
  var failed = false;
  stdout
    ..writeln()
    ..writeln("${'Package'.padRight(46)}${'Lines'.padLeft(12)}  Covered");
  for (final name in found.keys.toList()..sort()) {
    final f = found[name]!;
    final h = hit[name] ?? 0;
    totalFound += f;
    totalHit += h;
    final percent = f == 0 ? 100.0 : h * 100 / f;
    final threshold = _thresholds[name];
    final below = threshold != null && percent < threshold;
    if (below) failed = true;
    final minimum = threshold == null
        ? ''
        : ' (min ${threshold.toStringAsFixed(0)}%)';
    stdout.writeln(
      '${name.padRight(46)}${'$h/$f'.padLeft(12)}  '
      '${percent.toStringAsFixed(1)}%$minimum${below ? '  BELOW' : ''}',
    );
  }
  final total = totalFound == 0 ? 100.0 : totalHit * 100 / totalFound;
  stdout
    ..writeln()
    ..writeln(
      'Overall: $totalHit/$totalFound lines, ${total.toStringAsFixed(1)}%',
    );
  if (check && failed) {
    stderr.writeln('Coverage is below the threshold for at least one package.');
    exitCode = 1;
  }
}

String _packageOf(String path) {
  final match = RegExp(
    '^((?:packages/features|packages|apps)/[^/]+)/',
  ).firstMatch(path);
  return match?.group(1) ?? path;
}
