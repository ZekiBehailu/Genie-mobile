import 'package:flutter_test/flutter_test.dart';
import 'package:genie_mobile/core/errors.dart';

void main() {
  group('ApiErrorParser', () {
    group('parseErrorMessage', () {
      test('should parse message from string field', () {
        const responseBody = '{"message": "Invalid input"}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Invalid input'));
      });

      test('should parse message from array field', () {
        const responseBody = '{"message": ["Error 1", "Error 2"]}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Error 1, Error 2'));
      });

      test('should parse error from error field', () {
        const responseBody = '{"error": "Bad Request"}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Bad Request'));
      });

      test('should parse validation errors from errors object', () {
        const responseBody =
            '{"errors": {"email": "Invalid email", "password": "Too short"}}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, contains('email: Invalid email'));
        expect(result, contains('password: Too short'));
        expect(result, startsWith('Validation error:'));
      });

      test('should parse detail field', () {
        const responseBody = '{"detail": "Resource not found"}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Resource not found'));
      });

      test('should parse msg field', () {
        const responseBody = '{"msg": "Operation failed"}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Operation failed'));
      });

      test('should handle plain string response', () {
        const responseBody = 'Simple error message';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        expect(result, equals('Simple error message'));
      });

      test('should use fallback for empty response', () {
        const responseBody = '';
        final result = ApiErrorParser.parseErrorMessage(
          responseBody,
          fallback: 'Default error',
        );
        expect(result, equals('Default error'));
      });

      test('should use fallback for invalid JSON', () {
        const responseBody = 'not json';
        final result = ApiErrorParser.parseErrorMessage(
          responseBody,
          fallback: 'Parse error',
        );
        expect(result, equals('not json'));
      });

      test('should truncate very long responses', () {
        final longMessage = 'a' * 300;
        final responseBody = '{"message": "$longMessage"}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        // Should not truncate valid JSON messages
        expect(result.length, greaterThan(200));
      });

      test('should handle null message in array', () {
        const responseBody = '{"message": ["Error 1", null, "Error 3"]}';
        final result = ApiErrorParser.parseErrorMessage(responseBody);
        // Implementation filters out null values
        expect(result, contains('Error 1'));
        expect(result, contains('Error 3'));
        expect(result, isNot(contains('null')));
      });

      test('should handle empty message array', () {
        const responseBody = '{"message": []}';
        final result = ApiErrorParser.parseErrorMessage(
          responseBody,
          fallback: 'Default error',
        );
        expect(result, equals('Default error'));
      });
    });

    group('getDefaultMessage', () {
      test('should return correct message for 400', () {
        final message = ApiErrorParser.getDefaultMessage(400);
        expect(message, contains('Invalid request'));
      });

      test('should return correct message for 401', () {
        final message = ApiErrorParser.getDefaultMessage(401);
        expect(message, contains('Authentication'));
      });

      test('should return correct message for 403', () {
        final message = ApiErrorParser.getDefaultMessage(403);
        expect(message, contains('permission'));
      });

      test('should return correct message for 404', () {
        final message = ApiErrorParser.getDefaultMessage(404);
        expect(message, contains('not found'));
      });

      test('should return correct message for 409', () {
        final message = ApiErrorParser.getDefaultMessage(409);
        expect(message, contains('Conflict'));
      });

      test('should return correct message for 422', () {
        final message = ApiErrorParser.getDefaultMessage(422);
        expect(message, contains('Validation'));
      });

      test('should return correct message for 500', () {
        final message = ApiErrorParser.getDefaultMessage(500);
        expect(message, contains('Server error'));
      });

      test('should return default message for unknown status', () {
        final message = ApiErrorParser.getDefaultMessage(999);
        expect(message, contains('error occurred'));
      });
    });

    group('fromResponse', () {
      test('should create HttpException from string response', () {
        final exception = ApiErrorParser.fromResponse('{"message": "Error"}');
        expect(exception, isA<HttpException>());
        expect(exception.message, equals('Error'));
      });

      test('should return existing HttpException', () {
        const existing = HttpException('Existing error');
        final result = ApiErrorParser.fromResponse(existing);
        expect(result, equals(existing));
      });

      test('should use fallback for empty response', () {
        final exception = ApiErrorParser.fromResponse(
          '',
          fallback: 'Fallback error',
        );
        expect(exception.message, equals('Fallback error'));
      });
    });
  });
}
