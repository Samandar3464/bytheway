const _uzbekCode = '998';
final _international = RegExp(r'^[1-9]\d{7,14}$');

/// "90 123 45 67" va "+998 90 123-45-67" ni bir xil ko'rinishga keltiradi.
/// Raqamga o'xshamasa, `null`.
String? parsePhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  final isLocal = digits.length == 9 && !input.trimLeft().startsWith('+');
  final full = isLocal ? '$_uzbekCode$digits' : digits;
  final isTooShort = full.startsWith(_uzbekCode) && full.length != 12;
  return _international.hasMatch(full) && !isTooShort ? '+$full' : null;
}
