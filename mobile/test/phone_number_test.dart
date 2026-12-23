import 'package:bytheway/features/auth/domain/phone_number.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('adds the country code to a full number', () {
    for (final input in ['901234567', '90 123 45 67', '+998 (90) 123-45-67']) {
      expect(parsePhone(input), '+998901234567', reason: input);
    }
    // 99 bilan boshlanadigan raqamni kod deb o'ylamaslik kerak
    expect(parsePhone('99 812 34 56'), '+998998123456');
  });

  test('rejects incomplete numbers', () {
    for (final input in ['', '90 123', '+998 90 123']) {
      expect(parsePhone(input), isNull, reason: input);
    }
  });

  group('while typing', () {
    TextEditingValue at(String text, int cursor) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    TextEditingValue type(TextEditingValue before, TextEditingValue after) =>
        LocalPhoneFormatter().formatEditUpdate(before, after);

    test('groups digits', () {
      expect(type(at('90', 2), at('901', 3)), at('90 1', 4));
    });

    test('ignores a tenth digit', () {
      final full = at('90 123 45 67', 12);
      expect(type(full, at('90 123 45 678', 13)), full);
    });

    test('drops the country code from a pasted number', () {
      expect(type(at('', 0), at('+998901234567', 13)), at('90 123 45 67', 12));
    });

    test('keeps the cursor when a digit is added in the middle', () {
      expect(type(at('90 13', 4), at('90 123', 5)), at('90 123', 5));
    });
  });
}
