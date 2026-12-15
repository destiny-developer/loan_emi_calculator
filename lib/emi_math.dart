import 'dart:math' as math;

/// Tenure is entered in months or years and always calculated in months.
enum TenureUnit { months, years }

/// ₹1,00,00,00,000.00 — large enough for a home loan, small enough to reject junk.
const int maxPrincipalCents = 100000000000;
const double maxAnnualRatePercent = 100;
const int maxTenureMonths = 600;
const int maxTenureYears = 50;

final RegExp _moneyPattern = RegExp(r'^\d+(\.\d{1,2})?$');
final RegExp _wholeNumber = RegExp(r'^\d+$');

class EmiValidation {
  const EmiValidation({this.amount, this.rate, this.tenure});

  final String? amount;
  final String? rate;
  final String? tenure;

  bool get isValid => amount == null && rate == null && tenure == null;
}

class EmiResult {
  const EmiResult({
    required this.monthlyEmiCents,
    required this.totalInterestCents,
    required this.totalPaymentCents,
    required this.tenureMonths,
    required this.finalAdjustmentCents,
  });

  final int monthlyEmiCents;
  final int totalInterestCents;
  final int totalPaymentCents;
  final int tenureMonths;

  /// Paise added to the final instalment when rounded EMIs do not sum to the
  /// principal. Non-zero only for a 0% loan that does not divide evenly.
  final int finalAdjustmentCents;
}

EmiValidation validateEmiInput({
  required String amount,
  required String rate,
  required String tenure,
  required TenureUnit unit,
}) {
  return EmiValidation(
    amount: _validateAmount(amount),
    rate: _validateRate(rate),
    tenure: _validateTenure(tenure, unit),
  );
}

/// Returns a result when every field is valid.
EmiResult? calculateFromText({
  required String amount,
  required String rate,
  required String tenure,
  required TenureUnit unit,
}) {
  if (!validateEmiInput(
    amount: amount,
    rate: rate,
    tenure: tenure,
    unit: unit,
  ).isValid) {
    return null;
  }

  final months = unit == TenureUnit.years
      ? int.parse(_normalize(tenure)) * 12
      : int.parse(_normalize(tenure));

  return calculateEmi(
    principalCents: _parseMoneyToCents(_normalize(amount)),
    annualRatePercent: double.parse(_normalize(rate)),
    tenureMonths: months,
  );
}

EmiResult calculateEmi({
  required int principalCents,
  required double annualRatePercent,
  required int tenureMonths,
}) {
  if (principalCents <= 0 || principalCents > maxPrincipalCents) {
    throw ArgumentError.value(principalCents, 'principalCents');
  }
  if (annualRatePercent < 0 || annualRatePercent > maxAnnualRatePercent) {
    throw ArgumentError.value(annualRatePercent, 'annualRatePercent');
  }
  if (tenureMonths < 1 || tenureMonths > maxTenureMonths) {
    throw ArgumentError.value(tenureMonths, 'tenureMonths');
  }

  if (annualRatePercent == 0) {
    final emiCents = _roundDiv(principalCents, tenureMonths);
    return EmiResult(
      monthlyEmiCents: emiCents,
      totalInterestCents: 0,
      totalPaymentCents: principalCents,
      tenureMonths: tenureMonths,
      finalAdjustmentCents: principalCents - emiCents * tenureMonths,
    );
  }

  final principal = principalCents / 100.0;
  final monthlyRate = annualRatePercent / 12 / 100;
  final growth = math.pow(1 + monthlyRate, tenureMonths).toDouble();
  final rawEmi = principal * monthlyRate * growth / (growth - 1);
  final emiCents = _roundToCents(rawEmi);
  final totalPaymentCents = emiCents * tenureMonths;

  return EmiResult(
    monthlyEmiCents: emiCents,
    totalInterestCents: totalPaymentCents - principalCents,
    totalPaymentCents: totalPaymentCents,
    tenureMonths: tenureMonths,
    finalAdjustmentCents: 0,
  );
}

String formatInrFromCents(int cents) {
  final negative = cents < 0;
  final absolute = cents.abs();
  final whole = _groupIndianDigits((absolute ~/ 100).toString());
  final fraction = (absolute % 100).toString().padLeft(2, '0');
  return '${negative ? '-' : ''}₹$whole.$fraction';
}

String? _validateAmount(String raw) {
  final text = _normalize(raw);
  if (text.isEmpty) return 'Enter the loan amount.';
  if (!_moneyPattern.hasMatch(text)) {
    return 'Enter a positive amount with up to 2 decimal places.';
  }
  final cents = _parseMoneyToCents(text);
  if (cents <= 0) {
    return 'Enter a positive amount with up to 2 decimal places.';
  }
  if (cents > maxPrincipalCents) {
    return 'Enter an amount up to ₹1,00,00,00,000.';
  }
  return null;
}

String? _validateRate(String raw) {
  final text = _normalize(raw);
  if (text.isEmpty) return 'Enter the annual interest rate.';
  if (!_moneyPattern.hasMatch(text)) {
    return 'Enter a rate from 0 to 100, with up to 2 decimal places.';
  }
  final rate = double.parse(text);
  if (rate > maxAnnualRatePercent) {
    return 'Enter a rate from 0 to 100, with up to 2 decimal places.';
  }
  return null;
}

String? _validateTenure(String raw, TenureUnit unit) {
  final text = _normalize(raw);
  final max = unit == TenureUnit.years ? maxTenureYears : maxTenureMonths;
  final noun = unit == TenureUnit.years ? 'years' : 'months';
  if (text.isEmpty) return 'Enter the tenure in $noun.';
  if (!_wholeNumber.hasMatch(text)) {
    return 'Enter a whole number of $noun from 1 to $max.';
  }
  final value = int.parse(text);
  if (value < 1 || value > max) {
    return 'Enter a whole number of $noun from 1 to $max.';
  }
  return null;
}

String _normalize(String raw) =>
    raw.trim().replaceAll(',', '').replaceAll(' ', '');

int _parseMoneyToCents(String normalized) {
  final parts = normalized.split('.');
  final whole = int.parse(parts[0]);
  final fraction = parts.length == 1 ? 0 : int.parse(parts[1].padRight(2, '0'));
  return whole * 100 + fraction;
}

int _roundToCents(double rupees) {
  final text = rupees.toStringAsFixed(2);
  final negative = text.startsWith('-');
  final parts = text.replaceFirst('-', '').split('.');
  final cents = int.parse(parts[0]) * 100 + int.parse(parts[1]);
  return negative ? -cents : cents;
}

/// Round half up for a positive integer division.
int _roundDiv(int numerator, int denominator) {
  return (numerator + denominator ~/ 2) ~/ denominator;
}

String _groupIndianDigits(String digits) {
  if (digits.length <= 3) return digits;
  final tail = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (head.length > 2) {
    groups.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) groups.insert(0, head);
  return '${groups.join(',')},$tail';
}
