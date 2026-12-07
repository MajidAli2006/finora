import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

extension PumpApp on WidgetTester {
  /// Pumps [child] inside a Finora-themed [MaterialApp] with the design
  /// system strings and any [localizationsDelegates] a feature needs.
  ///
  /// [width] and [height] set the logical window so responsive layouts can
  /// be tested at every size class.
  Future<void> pumpApp(
    Widget child, {
    List<LocalizationsDelegate<Object?>> localizationsDelegates = const [],
    Locale locale = const Locale('en'),
    double width = 390,
    double height = 844,
    bool dark = false,
    bool reduceMotion = false,
    double textScale = 1,
    NavigatorObserver? navigatorObserver,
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
          navigatorObservers: [?navigatorObserver],
          localizationsDelegates: [
            ...localizationsDelegates,
            ...DesignSystemLocalizations.localizationsDelegates,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: const [Locale('en'), Locale('ar')],
          home: Scaffold(body: child),
        ),
      ),
    );
  }
}
