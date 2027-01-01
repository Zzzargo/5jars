import 'package:decimal/decimal.dart';
import 'package:decimal/intl.dart';
import 'package:intl/intl.dart';

const String currency = 'RON';

// Formats decimals directly, without going through floating point
final DecimalFormatter _formatter = DecimalFormatter(
  NumberFormat.currency(locale: 'ro', name: currency, decimalDigits: 2),
);

/// The only format of money in the app: `1.500,00 RON`
String formatMoney(Decimal amount) => _formatter.format(amount);
