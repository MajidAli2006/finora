// Enforces the dependency rules of the workspace. Run from the repository
// root:
//
//   dart run scripts/check_architecture.dart
//
// The rules are the ones the architecture documents promise:
//
//   * Infrastructure packages depend on `finora_core` only (feature flags may
//     also use storage). They never depend on the design system, features or
//     the app.
//   * The design system depends on no other workspace package.
//   * Features depend on infrastructure and the design system. The few
//     feature-to-feature edges are whitelisted below with their reasons;
//     each goes through the other feature's public barrel, whether for a
//     domain contract or for a screen that embeds another feature's list.
//   * Only `finora_testing` and the apps may depend on everything.
//   * No package imports or exports another package's `src/` directory;
//     the public barrel is the only door.
//   * Domain layers are pure Dart: no Flutter, no networking, no storage.
//   * Presentation layers never touch Dio or Hive directly.
import 'dart:io';

const _infrastructure = {
  'finora_core',
  'finora_networking',
  'finora_storage',
  'finora_security',
  'finora_analytics',
  'finora_feature_flags',
};

/// Feature-to-feature dependencies that are allowed, each with its reason.
const _featureEdges = <String, Map<String, String>>{
  'finora_accounts': {
    'finora_transactions': 'account detail lists the account activity',
  },
  'finora_spending_insights': {
    'finora_transactions': 'insights are computed from transactions',
  },
  'finora_dashboard': {
    'finora_accounts': 'the dashboard summarises accounts',
    'finora_transactions': 'the dashboard shows recent activity',
    'finora_savings_goals': 'the dashboard shows goal progress',
  },
};

const _domainForbidden = [
  'package:flutter',
  'package:dio',
  'package:hive',
  'package:finora_networking',
  'package:finora_storage',
];
const _presentationForbidden = ['package:dio', 'package:hive'];

void main() {
  final root = Directory.current;
  final packages = _findPackages(root);
  final violations = <String>[];

  for (final package in packages) {
    violations
      ..addAll(_checkPubspec(package))
      ..addAll(_checkImports(package));
  }

  if (violations.isEmpty) {
    stdout.writeln(
      'Architecture check passed for ${packages.length} packages.',
    );
    return;
  }
  stderr.writeln('Architecture violations:');
  for (final violation in violations) {
    stderr.writeln('  - $violation');
  }
  exitCode = 1;
}

final class _Package {
  _Package({required this.name, required this.dir, required this.deps});

  final String name;
  final Directory dir;
  final Set<String> deps;

  bool get isInfrastructure => _infrastructure.contains(name);
  bool get isDesignSystem => name == 'finora_design_system';
  bool get isTesting => name == 'finora_testing';
  bool get isFeature => dir.path.contains('/packages/features/');
  bool get isApp => dir.path.contains('/apps/');
}

List<_Package> _findPackages(Directory root) {
  final result = <_Package>[];
  for (final parent in ['packages', 'packages/features', 'apps']) {
    final dir = Directory('${root.path}/$parent');
    if (!dir.existsSync()) continue;
    for (final entry in dir.listSync()) {
      final pubspec = File('${entry.path}/pubspec.yaml');
      if (entry is! Directory || !pubspec.existsSync()) continue;
      final lines = pubspec.readAsLinesSync();
      final name = lines
          .firstWhere((l) => l.startsWith('name:'))
          .substring(5)
          .trim();
      result.add(
        _Package(name: name, dir: entry, deps: _workspaceDeps(lines)),
      );
    }
  }
  return result..sort((a, b) => a.name.compareTo(b.name));
}

/// Regular (non-dev) workspace dependencies declared in a pubspec.
Set<String> _workspaceDeps(List<String> lines) {
  final deps = <String>{};
  var inDependencies = false;
  for (final line in lines) {
    if (line.startsWith('dependencies:')) {
      inDependencies = true;
      continue;
    }
    if (line.isNotEmpty && !line.startsWith(' ')) inDependencies = false;
    if (!inDependencies) continue;
    final match = RegExp(r'^  (finora_\w+):').firstMatch(line);
    if (match != null) deps.add(match.group(1)!);
  }
  return deps;
}

List<String> _checkPubspec(_Package package) {
  final violations = <String>[];
  for (final dep in package.deps) {
    final allowed = switch (package) {
      _ when package.isApp || package.isTesting => true,
      _ when package.isDesignSystem => false,
      _ when package.isInfrastructure =>
        dep == 'finora_core' ||
            (package.name == 'finora_feature_flags' && dep == 'finora_storage'),
      _ when package.isFeature =>
        _infrastructure.contains(dep) ||
            dep == 'finora_design_system' ||
            (_featureEdges[package.name]?.containsKey(dep) ?? false),
      _ => false,
    };
    if (!allowed) {
      violations.add('${package.name} must not depend on $dep (pubspec)');
    }
  }
  return violations;
}

List<String> _checkImports(_Package package) {
  final violations = <String>[];
  final lib = Directory('${package.dir.path}/lib');
  if (!lib.existsSync()) return violations;
  final files = lib
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => !f.path.contains('/generated/'));
  // Exports count as much as imports: a barrel that re-exports a transport
  // type hands it to every importer.
  final srcImport = RegExp(
    r"""^(?:import|export) ['"]package:(finora_\w+)/src/""",
  );
  final anyImport = RegExp("""^(?:import|export) ['"]([^'"]+)['"]""");

  for (final file in files) {
    final relative = file.path.substring(package.dir.path.length + 1);
    final layer = _layerOf(relative);
    for (final line in file.readAsLinesSync()) {
      final src = srcImport.firstMatch(line);
      if (src != null && src.group(1) != package.name) {
        violations.add(
          '$relative in ${package.name} imports ${src.group(1)}/src; '
          'use its public API',
        );
      }
      final import = anyImport.firstMatch(line)?.group(1);
      if (import == null) continue;
      final forbidden = switch (layer) {
        'domain' => _domainForbidden,
        'presentation' => _presentationForbidden,
        _ => const <String>[],
      };
      for (final prefix in forbidden) {
        if (import.startsWith(prefix)) {
          violations.add(
            '$relative in ${package.name} ($layer) imports $import',
          );
        }
      }
    }
  }
  return violations;
}

String? _layerOf(String relativePath) {
  for (final layer in ['domain', 'data', 'presentation']) {
    if (relativePath.contains('/$layer/')) return layer;
  }
  return null;
}
