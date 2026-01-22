/// Type-safe result type for handling success and failure cases
sealed class Result<T> {
  const Result();
}

/// Success result containing data
final class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

/// Failure result containing error
final class Failure<T> extends Result<T> {
  const Failure(this.error, [this.stackTrace]);
  final Object error;
  final StackTrace? stackTrace;

  String get message {
    if (error is AppError) {
      return (error as AppError).message;
    }
    return error.toString();
  }
}

/// Extension methods for Result
extension ResultExtensions<T> on Result<T> {
  /// Check if result is success
  bool get isSuccess => this is Success<T>;

  /// Check if result is failure
  bool get isFailure => this is Failure<T>;

  /// Get data if success, otherwise null
  T? get dataOrNull => isSuccess ? (this as Success<T>).data : null;

  /// Get error if failure, otherwise null
  Object? get errorOrNull => isFailure ? (this as Failure<T>).error : null;

  /// Fold result into a single value
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Object error) onFailure,
  }) {
    return switch (this) {
      Success(:final data) => onSuccess(data),
      Failure(:final error) => onFailure(error),
    };
  }
}

/// Base class for application errors
abstract class AppError implements Exception {
  const AppError(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Network-related errors
class NetworkError extends AppError {
  const NetworkError([super.message = 'Network connection failed']);
}

/// Authentication errors
class AuthError extends AppError {
  const AuthError([super.message = 'Authentication failed']);
}

/// Validation errors
class ValidationError extends AppError {
  const ValidationError([super.message = 'Validation failed']);
}

/// Server errors
class ServerError extends AppError {
  const ServerError([super.message = 'Server error occurred']);
}

/// Not found errors
class NotFoundError extends AppError {
  const NotFoundError([super.message = 'Resource not found']);
}

/// Conflict errors
class ConflictError extends AppError {
  const ConflictError([super.message = 'Resource conflict']);
}
