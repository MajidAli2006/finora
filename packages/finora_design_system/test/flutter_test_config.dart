import 'dart:async';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Share of pixels that may differ before a golden fails.
///
/// Goldens are rendered with the CI configuration (Ahem font, no shadows) so
/// one set of files serves every machine, but Linux and macOS still round
/// column widths and rasterise anti-aliased edges slightly differently: the
/// largest group measured 0.6% between the two. Any visible change to a
/// component, its colour or its layout moves far more than this.
const double _tolerance = 0.01;

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final comparator = goldenFileComparator;
  if (comparator is LocalFileComparator) {
    goldenFileComparator = _TolerantGoldenComparator(comparator.basedir);
  }
  return AlchemistConfig.runWithConfig(
    config: const AlchemistConfig(
      platformGoldensConfig: PlatformGoldensConfig(enabled: false),
      ciGoldensConfig: CiGoldensConfig(),
    ),
    run: testMain,
  );
}

/// The standard local comparator with the pass decision widened by
/// [_tolerance]; file resolution, golden updates and the failure images
/// written on a miss are unchanged.
class _TolerantGoldenComparator extends LocalFileComparator {
  /// The base class derives its directory from a file inside it, so the
  /// runner's directory is handed over as a file path within it.
  _TolerantGoldenComparator(Uri basedir)
    : super(basedir.resolve('flutter_test_config.dart'));

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    try {
      if (result.passed || result.diffPercent <= _tolerance) {
        return true;
      }
      throw FlutterError(
        await generateFailureOutput(result, golden, basedir),
      );
    } finally {
      result.dispose();
    }
  }
}
