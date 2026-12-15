import 'package:flutter_test/flutter_test.dart';
import 'package:loan_emi_calculator/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows EMI and total interest for a valid loan', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    await tester.pumpWidget(const LoanEmiApp());

    expect(
      find.text('Enter the loan amount, interest rate, and tenure.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('monthly-emi')), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Loan amount'),
      '1,00,000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Annual interest rate'),
      '10',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Tenure'), '12');
    await tester.pump();

    expect(find.byKey(const Key('monthly-emi')), findsOneWidget);
    expect(find.text('₹8,791.59'), findsOneWidget);
    expect(find.text('₹5,499.08'), findsOneWidget);
    expect(find.text('₹1,05,499.08'), findsOneWidget);
    expect(find.byKey(const Key('adjustment-note')), findsNothing);
  });

  testWidgets('shows validation and a zero-interest adjustment', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    await tester.pumpWidget(const LoanEmiApp());

    await tester.enterText(
      find.widgetWithText(TextField, 'Annual interest rate'),
      '10',
    );
    await tester.pump();
    expect(
      find.text('Enter the loan amount, interest rate, and tenure.'),
      findsOneWidget,
    );

    await tester.enterText(find.widgetWithText(TextField, 'Loan amount'), '0');
    await tester.enterText(
      find.widgetWithText(TextField, 'Annual interest rate'),
      '101',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Tenure'), '0');
    await tester.pump();

    expect(
      find.text('Enter a positive amount with up to 2 decimal places.'),
      findsOneWidget,
    );
    expect(
      find.text('Enter a rate from 0 to 100, with up to 2 decimal places.'),
      findsOneWidget,
    );
    expect(
      find.text('Enter a whole number of months from 1 to 600.'),
      findsOneWidget,
    );
    expect(
      find.text('Fix the highlighted fields to calculate EMI.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Loan amount'),
      '100000',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Annual interest rate'),
      '0',
    );
    await tester.enterText(find.widgetWithText(TextField, 'Tenure'), '12');
    await tester.pump();

    expect(find.text('₹8,333.33'), findsOneWidget);
    expect(find.text('₹0.00'), findsOneWidget);
    expect(find.byKey(const Key('adjustment-note')), findsOneWidget);

    await tester.tap(find.text('Years'));
    await tester.pump();
    expect(
      find.text('Enter a whole number of years from 1 to 50.'),
      findsNothing,
    );

    await tester.enterText(find.widgetWithText(TextField, 'Tenure'), '51');
    await tester.pump();
    expect(
      find.text('Enter a whole number of years from 1 to 50.'),
      findsOneWidget,
    );
  });
}
