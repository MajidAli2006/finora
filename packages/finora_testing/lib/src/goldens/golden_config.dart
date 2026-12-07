import 'package:alchemist/alchemist.dart';
import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';

/// Runs golden tests with CI goldens only, so one set of files passes on
/// every machine. Call from each package's `flutter_test_config.dart`.
Future<void> runGoldenTests(Future<void> Function() testMain) =>
    AlchemistConfig.runWithConfig(
      config: const AlchemistConfig(
        platformGoldensConfig: PlatformGoldensConfig(enabled: false),
        ciGoldensConfig: CiGoldensConfig(),
      ),
      run: testMain,
    );

/// Wraps a golden scenario in the Finora theme and localisations without a
/// nested MaterialApp, which alchemist's layout cannot host.
final class GoldenThemed extends StatelessWidget {
  const GoldenThemed({
    required this.child,
    super.key,
    this.dark = false,
    this.localizationsDelegates = const [],
    this.width = 390,
  });

  final Widget child;
  final bool dark;
  final List<LocalizationsDelegate<Object?>> localizationsDelegates;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = dark ? FinoraTheme.dark() : FinoraTheme.light();
    return Localizations.override(
      context: context,
      delegates: [
        ...localizationsDelegates,
        ...DesignSystemLocalizations.localizationsDelegates,
      ],
      child: Theme(
        data: theme,
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(size: Size(width, 844)),
          child: SizedBox(
            width: width,
            child: Material(
              color: theme.scaffoldBackgroundColor,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
