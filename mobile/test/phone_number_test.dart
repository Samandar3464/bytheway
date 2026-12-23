import 'package:bytheway/features/auth/domain/phone_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('brings local and full numbers to one form', () {
    for (final input in [
      '901234567',
      '90 123 45 67',
      '998901234567',
      '+998 (90) 123-45-67',
    ]) {
      expect(parsePhone(input), '+998901234567', reason: input);
    }
  });

  test('accepts foreign numbers', () {
    expect(parsePhone('+7 912 345-67-89'), '+79123456789');
  });

  test('rejects incomplete numbers', () {
    for (final input in ['', '90 123', '+998 90 123', '998 90 123 45 67 8']) {
      expect(parsePhone(input), isNull, reason: input);
    }
  });
}
