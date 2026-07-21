import 'package:intl/intl.dart';

class FormatUtils {
  static final NumberFormat _fmt = NumberFormat('#,##0.00', 'en_US');

  /// Formatea cualquier número con comas y 2 decimales: 1,234.50
  static String number(double value) {
    return _fmt.format(value);
  }

  /// Formatea como moneda y si es positivo le añade el +, si es negativo el - antes de la moneda.
  /// Ej: +$ 1,200.00 o -$ 1,200.00
  static String difference(double value) {
    final absVal = _fmt.format(value.abs());
    final sign = value >= 0 ? '+' : '-';
    return '$sign\$ $absVal';
  }
}
