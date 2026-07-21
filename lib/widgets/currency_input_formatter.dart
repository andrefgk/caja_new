import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

class CurrencyInputFormatter extends TextInputFormatter {
  static final NumberFormat _formatter = NumberFormat('#,##0', 'en_US');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) {
      return newValue.copyWith(text: '');
    }

    // Remover comas existentes para procesar el número crudo
    String text = newValue.text.replaceAll(',', '');

    // Separar parte entera y decimal
    final parts = text.split('.');
    String intPart = parts[0];
    String? decPart = parts.length > 1 ? parts[1] : null;

    // Parsear la parte entera (evita crash si envían algo inválido)
    int? parsedInt = int.tryParse(intPart);
    if (parsedInt == null && intPart.isNotEmpty && intPart != '-') {
      return oldValue; // No es un número válido
    }

    // Limitar decimales a 2 dígitos
    if (decPart != null && decPart.length > 2) {
      return oldValue;
    }

    String newText = intPart.isNotEmpty && intPart != '-'
        ? _formatter.format(parsedInt)
        : intPart;

    if (text.contains('.')) {
      newText += '.${decPart ?? ''}';
    }

    // Mantener la posición del cursor
    return newValue.copyWith(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
