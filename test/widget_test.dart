import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cute_budget/main.dart';

void main() {
  testWidgets('paid installment is deducted from remaining salary', (WidgetTester tester) async {
    await tester.pumpWidget(const CuteBudgetApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Phone');
    await tester.enterText(fields.at(1), '100');
    await tester.tap(find.text('Add payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark paid'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    expect(find.text('฿2900.00'), findsOneWidget);
  });
}
