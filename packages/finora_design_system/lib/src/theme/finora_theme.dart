import 'package:finora_design_system/src/theme/finora_colors.dart';
import 'package:finora_design_system/src/tokens/finora_palette.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:finora_design_system/src/tokens/finora_typography.dart';
import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;

/// Builds the light and dark [ThemeData]. Component themes are tuned here so
/// plain Material widgets already look like Finora; the atoms layer adds
/// motion and the states Material lacks.
abstract final class FinoraTheme {
  static ThemeData light() => _build(Brightness.light, _lightColors);

  static ThemeData dark() => _build(Brightness.dark, _darkColors);

  static const FinoraColors _lightColors = FinoraColors(
    background: FinoraPalette.ink50,
    surface: FinoraPalette.white,
    surfaceElevated: FinoraPalette.white,
    surfaceMuted: FinoraPalette.ink100,
    border: FinoraPalette.ink200,
    textPrimary: FinoraPalette.ink900,
    textSecondary: FinoraPalette.ink700,
    textMuted: FinoraPalette.ink500,
    income: FinoraPalette.green700,
    incomeSoft: Color(0xFFE3F7EA),
    expense: FinoraPalette.rose500,
    expenseSoft: Color(0xFFFDE7EC),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFEF3D6),
    info: Color(0xFF0369A1),
    infoSoft: Color(0xFFE0F2FE),
    accent: FinoraPalette.indigo600,
    accentSoft: FinoraPalette.indigo50,
    skeletonBase: FinoraPalette.ink100,
    skeletonHighlight: FinoraPalette.white,
    shadow: FinoraPalette.indigo900,
    chartSeries: FinoraPalette.chart,
    brandGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        FinoraPalette.indigo600,
        FinoraPalette.violet500,
        Color(0xFFB556F3),
      ],
      stops: [0, 0.62, 1],
    ),
  );

  static const FinoraColors _darkColors = FinoraColors(
    background: FinoraPalette.night950,
    surface: FinoraPalette.night900,
    surfaceElevated: FinoraPalette.night800,
    surfaceMuted: FinoraPalette.night700,
    border: FinoraPalette.night700,
    textPrimary: FinoraPalette.night100,
    textSecondary: Color(0xFFC3C7D6),
    textMuted: FinoraPalette.night300,
    income: FinoraPalette.green300,
    incomeSoft: Color(0xFF13301F),
    expense: FinoraPalette.rose300,
    expenseSoft: Color(0xFF3A1622),
    warning: FinoraPalette.amber300,
    warningSoft: Color(0xFF3A2A0C),
    info: Color(0xFF7DD3FC),
    infoSoft: Color(0xFF0E2A3A),
    accent: FinoraPalette.indigo300,
    accentSoft: Color(0xFF232552),
    skeletonBase: FinoraPalette.night800,
    skeletonHighlight: FinoraPalette.night700,
    shadow: Color(0xFF000000),
    chartSeries: FinoraPalette.chart,
    brandGradient: LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        FinoraPalette.indigo500,
        FinoraPalette.violet500,
        Color(0xFFC26BF5),
      ],
      stops: [0, 0.62, 1],
    ),
  );

  static ThemeData _build(Brightness brightness, FinoraColors colors) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: isDark ? FinoraPalette.indigo900 : FinoraPalette.white,
      primaryContainer: colors.accentSoft,
      onPrimaryContainer: isDark
          ? FinoraPalette.indigo100
          : FinoraPalette.indigo700,
      secondary: isDark ? FinoraPalette.teal300 : FinoraPalette.teal700,
      onSecondary: isDark ? FinoraPalette.night950 : FinoraPalette.white,
      secondaryContainer: isDark
          ? const Color(0xFF0F2F2C)
          : const Color(0xFFD9F5F1),
      onSecondaryContainer: isDark
          ? FinoraPalette.teal300
          : FinoraPalette.teal700,
      tertiary: colors.warning,
      onTertiary: isDark ? FinoraPalette.night950 : FinoraPalette.white,
      error: colors.expense,
      onError: isDark ? FinoraPalette.night950 : FinoraPalette.white,
      errorContainer: colors.expenseSoft,
      onErrorContainer: colors.expense,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      surfaceContainerLowest: colors.background,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surfaceMuted,
      surfaceContainerHigh: colors.surfaceElevated,
      surfaceContainerHighest: colors.surfaceMuted,
      outline: colors.border,
      outlineVariant: colors.border,
      shadow: colors.shadow,
      scrim: const Color(0xFF000000),
      inverseSurface: isDark ? FinoraPalette.ink100 : FinoraPalette.ink900,
      onInverseSurface: isDark ? FinoraPalette.ink900 : FinoraPalette.ink50,
      inversePrimary: isDark
          ? FinoraPalette.indigo600
          : FinoraPalette.indigo300,
    );

    final textTheme = FinoraTypography.textTheme(
      colors.textPrimary,
      colors.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      canvasColor: colors.background,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(
        color: colors.border.withValues(alpha: isDark ? 0.9 : 0.7),
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        iconTheme: IconThemeData(color: colors.textPrimary),
        // Status bar icons must contrast with the page, not with the
        // (transparent) app bar colour Material would otherwise infer.
        systemOverlayStyle: brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: FinoraRadii.card,
          side: BorderSide(color: colors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: FinoraSpacing.lg,
          vertical: FinoraSpacing.lg,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textMuted),
        labelStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.expense),
        border: OutlineInputBorder(
          borderRadius: FinoraRadii.control,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: FinoraRadii.control,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: FinoraRadii.control,
          borderSide: BorderSide(color: colors.accent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: FinoraRadii.control,
          borderSide: BorderSide(color: colors.expense),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: FinoraRadii.control,
          borderSide: BorderSide(color: colors.expense, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 52),
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.border),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          shape: const StadiumBorder(),
          textStyle: textTheme.labelLarge,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.accent,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        highlightElevation: 0,
        extendedTextStyle: textTheme.labelLarge,
        shape: const StadiumBorder(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : colors.textMuted,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.accent
              : colors.surfaceMuted,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : colors.border,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.accent,
        side: BorderSide(color: colors.border),
        shape: const RoundedRectangleBorder(borderRadius: FinoraRadii.chip),
        labelStyle: textTheme.labelMedium,
        padding: const EdgeInsets.symmetric(
          horizontal: FinoraSpacing.md,
          vertical: FinoraSpacing.sm,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.textSecondary,
        titleTextStyle: textTheme.bodyLarge,
        subtitleTextStyle: textTheme.bodySmall,
        minVerticalPadding: FinoraSpacing.md,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: FinoraRadii.control,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: FinoraRadii.sheet),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: FinoraRadii.card),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        indicatorColor: colors.accentSoft,
        indicatorShape: const StadiumBorder(),
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? colors.accent
                : colors.textMuted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? colors.accent
                : colors.textMuted,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colors.surface,
        indicatorColor: colors.accentSoft,
        selectedIconTheme: IconThemeData(color: colors.accent),
        unselectedIconTheme: IconThemeData(color: colors.textMuted),
        selectedLabelTextStyle: textTheme.labelSmall?.copyWith(
          color: colors.accent,
        ),
        unselectedLabelTextStyle: textTheme.labelSmall,
        labelType: NavigationRailLabelType.all,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colors.accent,
        linearTrackColor: colors.surfaceMuted,
        circularTrackColor: colors.surfaceMuted,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(FinoraRadii.sm),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: scheme.onInverseSurface,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      extensions: [colors],
    );
  }
}
