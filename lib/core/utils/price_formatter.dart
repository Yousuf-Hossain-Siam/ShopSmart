import 'package:intl/intl.dart';

class PriceFormatter {
  static final _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static String format(num value) => _currency.format(value);
}
