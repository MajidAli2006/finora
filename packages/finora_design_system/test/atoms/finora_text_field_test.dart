import 'package:finora_design_system/finora_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump.dart';

void main() {
  testWidgets('shows helper text, then error text when provided', (
    tester,
  ) async {
    await tester.pumpThemed(
      const FinoraTextField(label: 'Email', helper: 'Work email preferred'),
    );
    expect(find.text('Work email preferred'), findsOneWidget);
    await tester.pumpThemed(
      const FinoraTextField(
        label: 'Email',
        helper: 'Work email preferred',
        errorText: 'Enter a valid email',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email'), findsOneWidget);
    expect(find.text('Work email preferred'), findsNothing);
  });

  testWidgets('reveal toggle flips obscuring and its own label', (
    tester,
  ) async {
    await tester.pumpThemed(
      const FinoraTextField(label: 'Password', obscure: true),
    );
    TextField field() => tester.widget<TextField>(find.byType(TextField));
    expect(field().obscureText, isTrue);
    expect(find.byTooltip('Show password'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(field().obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('forwards typed text to onChanged', (tester) async {
    String? last;
    await tester.pumpThemed(
      FinoraTextField(label: 'Name', onChanged: (v) => last = v),
    );
    await tester.enterText(find.byType(TextField), 'Finora');
    expect(last, 'Finora');
  });

  testWidgets('the field carries its label as an accessible name', (
    tester,
  ) async {
    await tester.pumpThemed(const FinoraTextField(label: 'Email'));
    expect(
      find.ancestor(
        of: find.byType(TextField),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && w.properties.label == 'Email',
        ),
      ),
      findsOneWidget,
    );
  });

  testWidgets('error text is announced as a live region', (tester) async {
    await tester.pumpThemed(
      const FinoraTextField(label: 'Email', errorText: 'Enter a valid email'),
    );
    await tester.pumpAndSettle();
    expect(
      find.ancestor(
        of: find.text('Enter a valid email'),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.liveRegion ?? false),
        ),
      ),
      findsOneWidget,
    );
  });
}
