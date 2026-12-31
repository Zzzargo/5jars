import 'package:decimal/decimal.dart';
import 'package:five_jars_ultra/shared/money_format.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class AmountField extends StatelessWidget {
  final TextEditingController _amountController;

  /// If given, bigger amounts are rejected
  final Decimal? available;

  const AmountField({
    super.key,
    required TextEditingController amountController,
    this.available,
  }) : _amountController = amountController;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: _amountController,
      decoration: const InputDecoration(
        labelText: 'Amount',
        suffixText: currency,
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        final val = double.tryParse(v);
        if (val == null || val <= 0) {
          return 'Enter a valid amount';
        }
        final available = this.available;
        if (available != null && Decimal.parse(v) > available) {
          return 'Only ${formatMoney(available)} available';
        }
        return null;
      },
    );
  }
}
