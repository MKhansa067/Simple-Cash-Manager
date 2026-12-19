import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _formatter = NumberFormat('#,###', 'id_ID');

  static String format(int amount, {String currency = 'IDR'}) {
    if (currency == 'USD') {
      return '\$ ${(amount / 16000).toStringAsFixed(2)}';
    } else if (currency == 'RUB') {
      return '₽ ${(amount / 170).toStringAsFixed(0)}';
    } else if (currency == 'KRW') {
      return '₩ ${(amount / 12).toStringAsFixed(0)}';
    } else if (currency == 'CNY') {
      return '¥ ${(amount / 2200).toStringAsFixed(2)}';
    }
    return 'Rp ${_formatter.format(amount).replaceAll(',', '.')}';
  }

  static String formatPlain(int amount) {
    return _formatter.format(amount).replaceAll(',', '.');
  }
}
