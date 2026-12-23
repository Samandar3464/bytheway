import 'package:bytheway/core/widgets/formats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('groups the digits of an Uzbek phone number', () {
    expect(formatPhone('+998901234567'), '+998 90 123 45 67');
  });

  test('leaves other phone numbers as they are', () {
    expect(formatPhone('+77011234567'), '+77011234567');
  });
}
