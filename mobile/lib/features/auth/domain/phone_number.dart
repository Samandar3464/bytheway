import 'package:flutter/services.dart';

const uzbekCode = '+998';
const _localLength = 9;

/// Kod maydonda doim turadi, odam faqat qolgan to'qqizta raqamni yozadi.
/// Raqam to'liq bo'lmasa, `null`.
String? parsePhone(String input) {
  final digits = _localDigits(input);
  return digits.length == _localLength ? '$uzbekCode$digits' : null;
}

/// "901234567" ni yozilayotgan paytda "90 123 45 67" ko'rinishiga keltiradi.
/// Kodi bilan nusxalangan raqamdan kod olib tashlanadi.
class LocalPhoneFormatter extends TextInputFormatter {
  static const _groups = [2, 3, 2, 2];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = _localDigits(newValue.text);
    if (digits.length > _localLength) return oldValue;
    final cursor = newValue.selection.end < 0
        ? newValue.text.length
        : newValue.selection.end;
    final digitsAfterCursor = _digits(newValue.text.substring(cursor)).length;
    final text = _grouped(digits);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: _offsetFromEnd(text, digitsAfterCursor),
      ),
    );
  }

  static String _grouped(String digits) {
    final parts = <String>[];
    var start = 0;
    for (final length in _groups) {
      if (start >= digits.length) break;
      final end = (start + length).clamp(0, digits.length);
      parts.add(digits.substring(start, end));
      start = end;
    }
    return parts.join(' ');
  }

  static int _offsetFromEnd(String text, int digitsAfter) {
    var offset = text.length;
    for (var left = digitsAfter; left > 0 && offset > 0; offset--) {
      if (text[offset - 1] != ' ') left--;
    }
    return offset;
  }
}

String _digits(String text) => text.replaceAll(RegExp(r'\D'), '');

String _localDigits(String text) {
  final digits = _digits(text);
  final hasCode = digits.length > _localLength && digits.startsWith('998');
  return hasCode ? digits.substring(3) : digits;
}
