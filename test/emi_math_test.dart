import 'package:flutter_test/flutter_test.dart';
import 'package:loan_emi_calculator/emi_math.dart';

void main() {
  test('formats rupees with Indian grouping', () {
    expect(formatInrFromCents(879159), '₹8,791.59');
    expect(formatInrFromCents(549908), '₹5,499.08');
    expect(formatInrFromCents(10000000), '₹1,00,000.00');
    expect(formatInrFromCents(10549908), '₹1,05,499.08');
    expect(formatInrFromCents(100000000000), '₹1,00,00,00,000.00');
  });

  test('calculates a 10% one-year loan', () {
    final result = calculateEmi(
      principalCents: 10000000,
      annualRatePercent: 10,
      tenureMonths: 12,
    );

    expect(result.monthlyEmiCents, 879159);
    expect(result.totalInterestCents, 549908);
    expect(result.totalPaymentCents, 10549908);
    expect(result.finalAdjustmentCents, 0);
  });

  test('calculates 8.5% over 5 years', () {
    final result = calculateFromText(
      amount: '5,00,000',
      rate: '8.5',
      tenure: '5',
      unit: TenureUnit.years,
    );

    expect(result, isNotNull);
    expect(result!.tenureMonths, 60);
    expect(result.monthlyEmiCents, 1025827);
    expect(result.totalInterestCents, 11549620);
    expect(result.totalPaymentCents, 61549620);
  });

  test('zero interest divides the principal and keeps interest at zero', () {
    final even = calculateFromText(
      amount: '120000',
      rate: '0',
      tenure: '12',
      unit: TenureUnit.months,
    );
    expect(even!.monthlyEmiCents, 1000000);
    expect(even.totalInterestCents, 0);
    expect(even.totalPaymentCents, 12000000);
    expect(even.finalAdjustmentCents, 0);

    final uneven = calculateEmi(
      principalCents: 10000000,
      annualRatePercent: 0,
      tenureMonths: 12,
    );
    expect(uneven.monthlyEmiCents, 833333);
    expect(uneven.totalInterestCents, 0);
    expect(uneven.totalPaymentCents, 10000000);
    expect(uneven.finalAdjustmentCents, 4);
  });

  test('rejects empty, malformed, and out-of-range input', () {
    final empty = validateEmiInput(
      amount: '',
      rate: ' ',
      tenure: '',
      unit: TenureUnit.months,
    );
    expect(empty.amount, 'Enter the loan amount.');
    expect(empty.rate, 'Enter the annual interest rate.');
    expect(empty.tenure, 'Enter the tenure in months.');
    expect(empty.isValid, isFalse);

    final bad = validateEmiInput(
      amount: '0',
      rate: '100.01',
      tenure: '12.5',
      unit: TenureUnit.months,
    );
    expect(bad.amount, contains('positive'));
    expect(bad.rate, contains('0 to 100'));
    expect(bad.tenure, contains('whole number'));

    final huge = validateEmiInput(
      amount: '1000000001',
      rate: '-1',
      tenure: '601',
      unit: TenureUnit.months,
    );
    expect(huge.amount, contains('1,00,00,00,000'));
    expect(huge.rate, isNotNull);
    expect(huge.tenure, contains('1 to 600'));

    final years = validateEmiInput(
      amount: '1,00,000.50',
      rate: '100',
      tenure: '51',
      unit: TenureUnit.years,
    );
    expect(years.amount, isNull);
    expect(years.rate, isNull);
    expect(years.tenure, contains('1 to 50'));

    expect(
      calculateFromText(
        amount: '0',
        rate: '10',
        tenure: '12',
        unit: TenureUnit.months,
      ),
      isNull,
    );
  });
}
