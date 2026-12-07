import 'package:finora_design_system/l10n/generated/design_system_localizations.dart';
import 'package:finora_design_system/src/theme/finora_colors.dart';
import 'package:flutter/material.dart';

extension FinoraThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);

  TextTheme get textTheme => Theme.of(this).textTheme;

  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  FinoraColors get finoraColors => Theme.of(this).extension<FinoraColors>()!;

  DesignSystemLocalizations get dsL10n => DesignSystemLocalizations.of(this);

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
