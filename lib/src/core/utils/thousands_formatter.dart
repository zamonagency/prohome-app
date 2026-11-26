import 'package:flutter/services.dart';

/// Narx maydoni: faqat raqamlar, kiritish paytida "45 000" kabi guruhlanadi.
/// O'qishda [digitsOf] bilan bo'sh joylarni olib tashlang.
class ThousandsFormatter extends TextInputFormatter {
  const ThousandsFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = digitsOf(newValue.text);
    if (digits.isEmpty) return const TextEditingValue();
    final grouped = groupThousands(digits);
    // Kursor: o'ngdan nechta raqam bor edi — shuni saqlaymiz.
    final rightDigits = digitsOf(
      newValue.text.substring(
        newValue.selection.end.clamp(0, newValue.text.length),
      ),
    ).length;
    var pos = grouped.length;
    for (var seen = 0; pos > 0 && seen < rightDigits; pos--) {
      if (grouped[pos - 1] != ' ') seen++;
    }
    return TextEditingValue(
      text: grouped,
      selection: TextSelection.collapsed(offset: pos),
    );
  }
}

String digitsOf(String v) => v.replaceAll(RegExp(r'\D'), '');

/// "45000" → "45 000".
String groupThousands(String digits) {
  final d = digits.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && (d.length - i) % 3 == 0) b.write(' ');
    b.write(d[i]);
  }
  return b.toString();
}
