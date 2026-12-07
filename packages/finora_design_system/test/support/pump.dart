import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

extension DesignSystemPump on WidgetTester {
  /// Pumps [child] inside a themed, localised MaterialApp at [width] points.
  Future<void> pumpThemed(
    Widget child, {
    double width = 390,
    double height = 844,
    bool dark = false,
    bool reduceMotion = false,
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    view.physicalSize = Size(width, height);
    view.devicePixelRatio = 1;
    addTearDown(view.reset);
    await pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: Size(width, height),
          disableAnimations: reduceMotion,
          textScaler: TextScaler.linear(textScale),
        ),
        child: MaterialApp(
          theme: dark ? FinoraTheme.dark() : FinoraTheme.light(),
          locale: locale,
          localizationsDelegates:
              DesignSystemLocalizations.localizationsDelegates,
          supportedLocales: DesignSystemLocalizations.supportedLocales,
          home: Scaffold(body: child),
        ),
      ),
    );
  }
}
