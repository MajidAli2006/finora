import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  testWidgets('invokes onPressed when enabled', (tester) async {
    var taps = 0;
    await tester.pumpThemed(
      FinoraButton.primary(label: 'Continue', onPressed: () => taps++),
    );
    await tester.tap(find.text('Continue'));
    expect(taps, 1);
  });

  testWidgets('loading shows a spinner, hides the label and blocks taps', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpThemed(
      FinoraButton.primary(
        label: 'Save',
        loading: true,
        onPressed: () => taps++,
      ),
    );
    final handle = tester.ensureSemantics();
    // The spinner animates forever, so settle manually.
    await tester.pump(FinoraMotion.fast);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Save'), findsNothing);
    await tester.tap(find.byType(FinoraButton), warnIfMissed: false);
    expect(taps, 0);
    expect(find.bySemanticsLabel(RegExp('Save, Loading')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('null onPressed renders a disabled button', (tester) async {
    await tester.pumpThemed(
      const FinoraButton.secondary(label: 'Later', onPressed: null),
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('expand fills the available width', (tester) async {
    await tester.pumpThemed(
      FinoraButton.primary(label: 'Wide', onPressed: () {}, expand: true),
      width: 400,
    );
    expect(tester.getSize(find.byType(FilledButton)).width, 400);
  });
}
