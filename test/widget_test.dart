import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:basic_flutter_app/main.dart';

void main() {
  Future<void> tapKey(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(FilledButton, label));
    await tester.pump();
  }

  String displayValue(WidgetTester tester) {
    return tester
        .widget<Text>(find.byKey(const Key('calculator-display')))
        .data!;
  }

  testWidgets('calculates chained operations in sequence', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '1');
    await tapKey(tester, '+');
    await tapKey(tester, '2');
    await tapKey(tester, '×');
    await tapKey(tester, '3');
    await tapKey(tester, '=');

    expect(displayValue(tester), '9');
  });

  testWidgets('supports decimals, delete, and clear', (tester) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '1');
    await tapKey(tester, '2');
    await tapKey(tester, 'DEL');
    await tapKey(tester, '.');
    await tapKey(tester, '5');

    expect(displayValue(tester), '1.5');

    await tapKey(tester, 'AC');
    expect(displayValue(tester), '0');
  });

  testWidgets('shows an error for division by zero and recovers', (
    tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tapKey(tester, '8');
    await tapKey(tester, '÷');
    await tapKey(tester, '0');
    await tapKey(tester, '=');

    expect(displayValue(tester), 'Error');

    await tapKey(tester, 'AC');
    expect(displayValue(tester), '0');
  });
}
