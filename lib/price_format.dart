import 'package:flutter/services.dart';

/// Format harga Indonesia: `10000` → `Rp.10.000`
abstract final class PriceFormat {
  static String rupiah(num amount) => 'Rp.${_groupDigits(amount.round())}';

  static String digitsOnly(int amount) => _groupDigits(amount);

  static int parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  static String _groupDigits(int n) {
    final negative = n < 0;
    final s = n.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return negative ? '-${buf.toString()}' : buf.toString();
  }
}

/// Input harga: ketik angka → otomatis `10.000` (tanpa prefix Rp.)
class RupiahInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }

    final parsed = int.tryParse(digits);
    if (parsed == null) return oldValue;

    final formatted = PriceFormat.digitsOnly(parsed);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
