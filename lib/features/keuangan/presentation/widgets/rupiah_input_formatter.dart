import 'package:flutter/services.dart';

/// Memformat input angka dengan pemisah ribuan titik saat mengetik,
/// contoh: `1500000` -> `1.500.000` (PRD K-06).
class RupiahInputFormatter extends TextInputFormatter {
  const RupiahInputFormatter();

  /// Batas digit agar nilai tetap aman sebagai integer dan masuk akal untuk uang saku.
  static const int maxDigit = 12;

  /// Contoh: `1500000` -> `"1.500.000"`.
  static String format(int value) => _kelompokkan(value.toString());

  /// Contoh: `"1.500.000"` -> `1500000`. `null` jika tidak ada angka.
  static int? parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  static String _kelompokkan(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    digits = digits.replaceFirst(RegExp(r'^0+'), '');
    if (digits.length > maxDigit) digits = digits.substring(0, maxDigit);

    final formatted = _kelompokkan(digits);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
