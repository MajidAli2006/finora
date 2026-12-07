import 'package:finora_design_system/finora_design_system.dart';
import 'package:finora_widgetbook/src/use_cases/atoms.dart';
import 'package:finora_widgetbook/src/use_cases/charts.dart';
import 'package:finora_widgetbook/src/use_cases/molecules.dart';
import 'package:finora_widgetbook/src/use_cases/navigation.dart';
import 'package:finora_widgetbook/src/use_cases/tokens.dart';
import 'package:flutter/material.dart';
import 'package:widgetbook/widgetbook.dart';

/// Component catalogue for the design system. Every atom, molecule and
/// organism is browsable in both themes, both locales, at several viewports
/// and text scales, with knobs for the interesting props.
final class FinoraWidgetbook extends StatelessWidget {
  const FinoraWidgetbook({super.key});

  @override
  Widget build(BuildContext context) => Widgetbook.material(
    addons: [
      MaterialThemeAddon(
        themes: [
          WidgetbookTheme(name: 'Light', data: FinoraTheme.light()),
          WidgetbookTheme(name: 'Dark', data: FinoraTheme.dark()),
        ],
      ),
      LocalizationAddon(
        locales: DesignSystemLocalizations.supportedLocales,
        localizationsDelegates:
            DesignSystemLocalizations.localizationsDelegates,
      ),
      ViewportAddon([
        IosViewports.iPhone13,
        IosViewports.iPadPro11Inches,
        AndroidViewports.samsungGalaxyA50,
        MacosViewports.macbookPro,
      ]),
      TextScaleAddon(),
      AlignmentAddon(),
      InspectorAddon(),
    ],
    directories: [
      WidgetbookFolder(name: 'Tokens', children: tokenUseCases),
      WidgetbookFolder(name: 'Atoms', children: atomUseCases),
      WidgetbookFolder(name: 'Molecules', children: moleculeUseCases),
      WidgetbookFolder(name: 'Charts', children: chartUseCases),
      WidgetbookFolder(name: 'Navigation', children: navigationUseCases),
    ],
  );
}
