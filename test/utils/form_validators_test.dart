import 'package:flutter_test/flutter_test.dart';
import 'package:genie_mobile/common/utils/form_validators.dart';

void main() {
  group('FormValidators', () {
    group('validateEmail', () {
      test('returns null for valid email', () {
        expect(FormValidators.validateEmail('test@example.com'), null);
        expect(FormValidators.validateEmail('user.name@domain.co.uk'), null);
        expect(FormValidators.validateEmail('user+tag@example.com'), null);
      });

      test('returns error for null or empty', () {
        expect(FormValidators.validateEmail(null), 'Email is required');
        expect(FormValidators.validateEmail(''), 'Email is required');
        expect(FormValidators.validateEmail('  '), 'Email is required');
      });

      test('returns error for invalid format', () {
        expect(
          FormValidators.validateEmail('invalid'),
          'Please enter a valid email address',
        );
        expect(
          FormValidators.validateEmail('test@'),
          'Please enter a valid email address',
        );
        expect(
          FormValidators.validateEmail('@example.com'),
          'Please enter a valid email address',
        );
      });
    });

    group('validatePassword', () {
      test('returns null for valid password', () {
        expect(FormValidators.validatePassword('Str0ngP@ss'), null);
        expect(FormValidators.validatePassword('MyP@ssw0rd123'), null);
      });

      test('returns error for short password', () {
        expect(
          FormValidators.validatePassword('Short1!'),
          'Password must be at least 8 characters',
        );
      });

      test('returns error for missing requirements', () {
        expect(
          FormValidators.validatePassword('str0ngp@ss'),
          'Password must contain at least 1 uppercase letter',
        );
        expect(
          FormValidators.validatePassword('STR0NGP@SS'),
          'Password must contain at least 1 lowercase letter',
        );
        expect(
          FormValidators.validatePassword('StrongP@ss'),
          'Password must contain at least 1 number',
        );
        expect(
          FormValidators.validatePassword('Str0ngPass'),
          'Password must contain at least 1 special character',
        );
      });
    });

    group('validateName', () {
      test('returns null for valid name', () {
        expect(FormValidators.validateName('John'), null);
        expect(FormValidators.validateName('Mary-Jane'), null);
        expect(FormValidators.validateName("O'Brien"), null);
        expect(FormValidators.validateName('Jean Paul'), null);
      });

      test('returns error for null or empty', () {
        expect(FormValidators.validateName(null), 'Name is required');
        expect(FormValidators.validateName(''), 'Name is required');
      });

      test('returns error for invalid characters', () {
        expect(
          FormValidators.validateName('John123'),
          contains('can only contain letters'),
        );
        expect(
          FormValidators.validateName('John@Doe'),
          contains('can only contain letters'),
        );
      });

      test('returns error for too long name', () {
        final longName = 'a' * 41;
        expect(
          FormValidators.validateName(longName),
          'Name must be 1-40 characters',
        );
      });
    });

    group('validateUsername', () {
      test('returns null for valid username', () {
        expect(FormValidators.validateUsername('john'), null);
        expect(FormValidators.validateUsername('john_doe'), null);
        expect(FormValidators.validateUsername('user123'), null);
      });

      test('returns error for short username', () {
        expect(
          FormValidators.validateUsername('ab'),
          'Username must be at least 3 characters',
        );
      });

      test('returns error for long username', () {
        expect(
          FormValidators.validateUsername('a' * 21),
          'Username must be less than 20 characters',
        );
      });

      test('returns error for invalid characters', () {
        expect(
          FormValidators.validateUsername('user-name'),
          contains('alphanumeric'),
        );
        expect(
          FormValidators.validateUsername('user name'),
          contains('alphanumeric'),
        );
      });
    });

    group('validateZipCode', () {
      test('returns null for valid zip code', () {
        expect(FormValidators.validateZipCode('10001'), null);
        expect(FormValidators.validateZipCode('90210'), null);
        expect(FormValidators.validateZipCode('SW1A 1AA'), null);
      });

      test('returns error for null or empty', () {
        expect(FormValidators.validateZipCode(null), 'Zip code is required');
        expect(FormValidators.validateZipCode(''), 'Zip code is required');
      });

      test('returns error for too short or too long', () {
        expect(
          FormValidators.validateZipCode('12'),
          'Zip code must be 3-10 characters',
        );
        expect(
          FormValidators.validateZipCode('12345678901'),
          'Zip code must be 3-10 characters',
        );
      });
    });

    group('validateRequired', () {
      test('returns null for non-empty value', () {
        expect(FormValidators.validateRequired('value'), null);
      });

      test('returns error for null or empty', () {
        expect(FormValidators.validateRequired(null), 'Field is required');
        expect(FormValidators.validateRequired(''), 'Field is required');
      });

      test('uses custom field name in error', () {
        expect(
          FormValidators.validateRequired(null, fieldName: 'Address'),
          'Address is required',
        );
      });
    });

    group('validateOptional', () {
      test('always returns null', () {
        expect(FormValidators.validateOptional(null), null);
        expect(FormValidators.validateOptional(''), null);
        expect(FormValidators.validateOptional('value'), null);
      });
    });

    group('combine', () {
      test('returns first error from validators', () {
        final validator = FormValidators.combine([
          FormValidators.validateRequired,
          (value) => value!.length < 5 ? 'Too short' : null,
        ]);

        expect(validator(null), 'Field is required');
        expect(validator('abc'), 'Too short');
        expect(validator('12345'), null);
      });
    });
  });
}
