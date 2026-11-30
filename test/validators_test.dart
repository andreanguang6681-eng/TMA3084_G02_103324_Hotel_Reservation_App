import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects an empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects a name with fewer than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts a name with 3 or more characters', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('  Siti Aminah  '), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects an empty email', () {
      expect(validateEmail(''), 'Please enter your email');
    });

    test('rejects an invalid email', () {
      expect(validateEmail('ali@'), 'Enter a valid email address');
      expect(validateEmail('alimail.com'), 'Enter a valid email address');
    });

    test('accepts a valid email', () {
      expect(validateEmail('ali@mail.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects an empty phone number', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('rejects phone numbers with invalid length', () {
      expect(validatePhone('123456789'), 'Use 10 or 11 digits, numbers only');
    });

    test('rejects non-numeric phone numbers', () {
      expect(validatePhone('abcdefghij'), 'Use 10 or 11 digits, numbers only');
    });

    test('accepts 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects a null date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts a selected date', () {
      expect(validateCheckIn(DateTime(2026, 12, 20)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects an unaccepted policy', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts an accepted policy', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
