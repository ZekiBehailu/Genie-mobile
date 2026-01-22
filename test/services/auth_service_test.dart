import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:genie_mobile/data/services/auth_service.dart';
import 'package:mocktail/mocktail.dart';

class MockFlutterSecureStorage extends Mock implements FlutterSecureStorage {}

void main() {
  group('AuthService', () {
    late MockFlutterSecureStorage mockStorage;

    setUp(() {
      mockStorage = MockFlutterSecureStorage();
    });

    group('Token Management', () {
      test('saveTokens stores both session and refresh tokens', () async {
        when(
          () => mockStorage.write(
            key: any(named: 'key'),
            value: any(named: 'value'),
          ),
        ).thenAnswer((_) async => {});

        await AuthService.saveTokens(
          sessionToken: 'session123',
          refreshToken: 'refresh456',
        );

        verify(
          () => mockStorage.write(key: 'session_token', value: 'session123'),
        ).called(1);
        verify(
          () => mockStorage.write(key: 'refresh_token', value: 'refresh456'),
        ).called(1);
      });

      test('clearTokens removes both tokens', () async {
        when(() => mockStorage.delete(key: any(named: 'key')))
            .thenAnswer((_) async => {});

        await AuthService.clearTokens();

        verify(() => mockStorage.delete(key: 'session_token')).called(1);
        verify(() => mockStorage.delete(key: 'refresh_token')).called(1);
      });

      test('isSessionValid returns true when token exists', () async {
        when(() => mockStorage.read(key: 'session_token'))
            .thenAnswer((_) async => 'session123');

        final isValid = await AuthService.isSessionValid();

        expect(isValid, true);
      });

      test('isSessionValid returns false when token is null', () async {
        when(() => mockStorage.read(key: 'session_token'))
            .thenAnswer((_) async => null);

        final isValid = await AuthService.isSessionValid();

        expect(isValid, false);
      });
    });

    group('Email Validation', () {
      test('isValidEmail returns true for valid email', () {
        expect(AuthService.isValidEmail('test@example.com'), true);
        expect(AuthService.isValidEmail('user.name@domain.co.uk'), true);
        expect(AuthService.isValidEmail('user+tag@example.com'), true);
      });

      test('isValidEmail returns false for invalid email', () {
        expect(AuthService.isValidEmail('invalid'), false);
        expect(AuthService.isValidEmail('test@'), false);
        expect(AuthService.isValidEmail('@example.com'), false);
        expect(AuthService.isValidEmail('test @example.com'), false);
      });
    });

    group('Password Validation', () {
      test('validatePassword returns null for valid password', () {
        expect(AuthService.validatePassword('Str0ngP@ss'), null);
        expect(AuthService.validatePassword('MyP@ssw0rd123'), null);
      });

      test('validatePassword returns error for short password', () {
        expect(
          AuthService.validatePassword('Short1!'),
          'Password must be at least 8 characters',
        );
      });

      test('validatePassword returns error for missing uppercase', () {
        expect(
          AuthService.validatePassword('str0ngp@ss'),
          'Password must contain at least 1 uppercase letter',
        );
      });

      test('validatePassword returns error for missing lowercase', () {
        expect(
          AuthService.validatePassword('STR0NGP@SS'),
          'Password must contain at least 1 lowercase letter',
        );
      });

      test('validatePassword returns error for missing number', () {
        expect(
          AuthService.validatePassword('StrongP@ss'),
          'Password must contain at least 1 number',
        );
      });

      test('validatePassword returns error for missing special char', () {
        expect(
          AuthService.validatePassword('Str0ngPass'),
          'Password must contain at least 1 special character',
        );
      });
    });
  });
}
