import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'emi_math.dart';

/// Self-contained loan EMI calculator meant to fill a web page.
class EmiCalculator extends StatefulWidget {
  const EmiCalculator({super.key});

  @override
  State<EmiCalculator> createState() => _EmiCalculatorState();
}

class _EmiCalculatorState extends State<EmiCalculator> {
  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _tenureController = TextEditingController();

  TenureUnit _unit = TenureUnit.months;
  bool _amountTouched = false;
  bool _rateTouched = false;
  bool _tenureTouched = false;

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _tenureController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final validation = validateEmiInput(
      amount: _amountController.text,
      rate: _rateController.text,
      tenure: _tenureController.text,
      unit: _unit,
    );
    final result = calculateFromText(
      amount: _amountController.text,
      rate: _rateController.text,
      tenure: _tenureController.text,
      unit: _unit,
    );
    final theme = Theme.of(context);
    final amountError = _amountTouched ? validation.amount : null;
    final rateError = _rateTouched ? validation.rate : null;
    final tenureError = _tenureTouched ? validation.tenure : null;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFBF8F3),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2D8C8)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 28,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Loan EMI',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1C1915),
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Monthly instalment on a reducing balance.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: const Color(0xFF5E584E),
              ),
            ),
            const SizedBox(height: 22),
            _Field(
              label: 'Loan amount',
              controller: _amountController,
              errorText: amountError,
              prefix: '₹',
              hint: '5,00,000',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _amountTouched = true),
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Annual interest rate',
              controller: _rateController,
              errorText: rateError,
              suffix: '%',
              hint: '8.5',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _rateTouched = true),
            ),
            const SizedBox(height: 14),
            _Field(
              label: 'Tenure',
              controller: _tenureController,
              errorText: tenureError,
              hint: _unit == TenureUnit.months ? '60' : '5',
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() => _tenureTouched = true),
            ),
            const SizedBox(height: 10),
            SegmentedButton<TenureUnit>(
              expandedInsets: EdgeInsets.zero,
              segments: const [
                ButtonSegment(value: TenureUnit.months, label: Text('Months')),
                ButtonSegment(value: TenureUnit.years, label: Text('Years')),
              ],
              selected: {_unit},
              onSelectionChanged: (selection) {
                setState(() {
                  _unit = selection.first;
                  if (_tenureController.text.isNotEmpty) {
                    _tenureTouched = true;
                  }
                });
              },
            ),
            const SizedBox(height: 22),
            _ResultPanel(
              result: result,
              showFieldErrors:
                  amountError != null ||
                  rateError != null ||
                  tenureError != null,
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    required this.onChanged,
    required this.keyboardType,
    required this.hint,
    this.errorText,
    this.prefix,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final TextInputType keyboardType;
  final String hint;
  final String? errorText;
  final String? prefix;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        errorText: errorText,
        prefixText: prefix,
        suffixText: suffix,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
    );
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.result, required this.showFieldErrors});

  final EmiResult? result;
  final bool showFieldErrors;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = result;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1915),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: value == null
            ? Text(
                showFieldErrors
                    ? 'Fix the highlighted fields to calculate EMI.'
                    : 'Enter the loan amount, interest rate, and tenure.',
                key: const Key('emi-placeholder'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFE7DCC6),
                  height: 1.4,
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MONTHLY EMI',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFD7C4A0),
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatInrFromCents(value.monthlyEmiCents),
                    key: const Key('monthly-emi'),
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: const Color(0xFFF6EFE2),
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ResultLine(
                    label: 'Total interest',
                    value: formatInrFromCents(value.totalInterestCents),
                    valueKey: const Key('total-interest'),
                  ),
                  const SizedBox(height: 6),
                  _ResultLine(
                    label: 'Total payment',
                    value: formatInrFromCents(value.totalPaymentCents),
                    valueKey: const Key('total-payment'),
                  ),
                  if (value.finalAdjustmentCents != 0) ...[
                    const SizedBox(height: 12),
                    Text(
                      _adjustmentCopy(value.finalAdjustmentCents),
                      key: const Key('adjustment-note'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: const Color(0xFFD7C4A0),
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  String _adjustmentCopy(int cents) {
    final amount = formatInrFromCents(cents.abs());
    final direction = cents > 0 ? 'higher' : 'lower';
    return 'The final instalment is $amount $direction so repayments match the principal.';
  }
}

class _ResultLine extends StatelessWidget {
  const _ResultLine({
    required this.label,
    required this.value,
    required this.valueKey,
  });

  final String label;
  final String value;
  final Key valueKey;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: const Color(0xFFF6EFE2));
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, key: valueKey, style: style),
      ],
    );
  }
}
