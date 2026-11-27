
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('Name validation', () {
    test('rejects empty name', () {
      expect(validateName(''), 'Please enter your name');
    });

    test('rejects short name', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts valid name', () {
      expect(validateName('Alex'), isNull);
    });
  });

  group('Email validation', () {
    test('rejects empty email', () {
      expect(validateEmail(''), 'Please enter your email');
    });

    test('rejects invalid email', () {
      expect(validateEmail('alex@email'), 'Enter a valid email address');
    });

    test('accepts valid email', () {
      expect(validateEmail('alex@email.com'), isNull);
    });
  });

  group('Phone validation', () {
    test('rejects empty phone', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('rejects invalid phone', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
    });

    test('accepts valid phone', () {
      expect(validatePhone('0123456789'), isNull);
    });
  });

  test('rejects missing check-in date', () {
    expect(validateCheckIn(null), 'Choose a check-in date');
  });

  test('accepts selected check-in date', () {
    expect(validateCheckIn(DateTime(2026, 12, 1)), isNull);
  });

  test('rejects unaccepted policy', () {
    expect(validateAgreement(false), 'Please accept the hotel policy');
  });

  test('accepts agreed policy', () {
    expect(validateAgreement(true), isNull);
  });
}
