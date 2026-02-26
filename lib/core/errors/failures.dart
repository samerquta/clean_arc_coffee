/// Failure Classes for Error Handling
///
/// This module provides a hierarchy of failure classes used throughout the application
/// for consistent error handling with the Either type from dartz.
///
/// **Why Use Failure Classes Instead of Exceptions?**
///
/// 1. **Explicit Error Handling**: Using `Either<Failure, Success>` forces callers to
///    handle both success and failure cases, preventing unhandled exceptions.
///
/// 2. **Type Safety**: Each failure type carries specific information relevant to
///    that error category, enabling precise error handling.
///
/// 3. **Functional Approach**: Failures work seamlessly with functional programming
///    patterns like fold(), map(), and flatMap().
///
/// 4. **Testability**: Failure classes are easier to test than exceptions since
///    they're just regular return values.
///
/// **Usage Example:**
/// ```dart
/// final result = await repository.getData();
/// result.fold(
///   (failure) => showError(failure.message),
///   (data) => displayData(data),
/// );
/// ```
library;

import 'package:equatable/equatable.dart';

/// Abstract base class for all failures in the application.
///
/// Extends [Equatable] to enable value comparison between failure instances.
/// All concrete failure classes must extend this class.
///
/// **Properties:**
/// - [message]: Human-readable error message for display purposes.
/// - [code]: Optional error code for programmatic error handling.
/// - [stackTrace]: Optional stack trace for debugging.
abstract class Failure extends Equatable {
  /// Human-readable error message
  final String message;

  /// Optional error code for programmatic handling
  final String? code;

  /// Optional stack trace for debugging
  final StackTrace? stackTrace;

  const Failure({
    required this.message,
    this.code,
    this.stackTrace,
  });

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => '$runtimeType(message: $message, code: $code)';
}

// =============================================================================
// SERVER FAILURES
// =============================================================================

/// Failure representing server-side errors (HTTP 5xx, API errors).
///
/// Use this for errors that occur on the backend server, such as:
/// - Internal server errors (500)
/// - Service unavailable (503)
/// - Gateway timeout (504)
/// - API-specific error responses
class ServerFailure extends Failure {
  /// HTTP status code, if applicable
  final int? statusCode;

  const ServerFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.statusCode,
  });

  /// Factory for common server errors
  factory ServerFailure.internalError() => const ServerFailure(
        message: 'An internal server error occurred. Please try again later.',
        code: 'INTERNAL_ERROR',
        statusCode: 500,
      );

  factory ServerFailure.serviceUnavailable() => const ServerFailure(
        message: 'Service is temporarily unavailable. Please try again later.',
        code: 'SERVICE_UNAVAILABLE',
        statusCode: 503,
      );

  factory ServerFailure.timeout() => const ServerFailure(
        message: 'Request timed out. Please check your connection and try again.',
        code: 'TIMEOUT',
        statusCode: 504,
      );

  @override
  List<Object?> get props => [...super.props, statusCode];
}

// =============================================================================
// CACHE FAILURES
// =============================================================================

/// Failure representing local cache/storage errors.
///
/// Use this for errors related to local data persistence, such as:
/// - Database read/write errors
/// - SharedPreferences errors
/// - File system errors
/// - Data not found in cache
class CacheFailure extends Failure {
  const CacheFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });

  /// Factory for common cache errors
  factory CacheFailure.notFound() => const CacheFailure(
        message: 'Requested data not found in cache.',
        code: 'CACHE_NOT_FOUND',
      );

  factory CacheFailure.writeError() => const CacheFailure(
        message: 'Failed to write data to cache.',
        code: 'CACHE_WRITE_ERROR',
      );

  factory CacheFailure.readError() => const CacheFailure(
        message: 'Failed to read data from cache.',
        code: 'CACHE_READ_ERROR',
      );

  factory CacheFailure.expired() => const CacheFailure(
        message: 'Cached data has expired.',
        code: 'CACHE_EXPIRED',
      );
}

// =============================================================================
// NETWORK FAILURES
// =============================================================================

/// Failure representing network connectivity issues.
///
/// Use this for errors related to network availability, such as:
/// - No internet connection
/// - DNS resolution failures
/// - Connection refused
/// - SSL/TLS errors
class NetworkFailure extends Failure {
  const NetworkFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });

  /// Factory for common network errors
  factory NetworkFailure.noConnection() => const NetworkFailure(
        message: 'No internet connection. Please check your network settings.',
        code: 'NO_CONNECTION',
      );

  factory NetworkFailure.connectionRefused() => const NetworkFailure(
        message: 'Connection refused. The server may be down.',
        code: 'CONNECTION_REFUSED',
      );

  factory NetworkFailure.sslError() => const NetworkFailure(
        message: 'Secure connection failed. Please try again.',
        code: 'SSL_ERROR',
      );

  factory NetworkFailure.dnsError() => const NetworkFailure(
        message: 'Could not resolve server address.',
        code: 'DNS_ERROR',
      );
}

// =============================================================================
// VALIDATION FAILURES
// =============================================================================

/// Failure representing input validation errors.
///
/// Use this for errors related to invalid user input or data validation, such as:
/// - Invalid email format
/// - Required field missing
/// - Value out of range
/// - Business rule violations
class ValidationFailure extends Failure {
  /// The field that failed validation, if applicable
  final String? field;

  const ValidationFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.field,
  });

  /// Factory for common validation errors
  factory ValidationFailure.required(String field) => ValidationFailure(
        message: '$field is required.',
        code: 'REQUIRED_FIELD',
        field: field,
      );

  factory ValidationFailure.invalidFormat(String field) => ValidationFailure(
        message: '$field has an invalid format.',
        code: 'INVALID_FORMAT',
        field: field,
      );

  factory ValidationFailure.outOfRange(String field, {num? min, num? max}) {
    String rangeMessage = '$field is out of range';
    if (min != null && max != null) {
      rangeMessage = '$field must be between $min and $max';
    } else if (min != null) {
      rangeMessage = '$field must be at least $min';
    } else if (max != null) {
      rangeMessage = '$field must be at most $max';
    }
    return ValidationFailure(
      message: rangeMessage,
      code: 'OUT_OF_RANGE',
      field: field,
    );
  }

  @override
  List<Object?> get props => [...super.props, field];
}

// =============================================================================
// AUTHENTICATION FAILURES
// =============================================================================

/// Failure representing authentication and authorization errors.
///
/// Use this for errors related to user authentication, such as:
/// - Invalid credentials
/// - Session expired
/// - Unauthorized access
/// - Token refresh failures
class AuthFailure extends Failure {
  const AuthFailure({
    required super.message,
    super.code,
    super.stackTrace,
  });

  /// Factory for common auth errors
  factory AuthFailure.invalidCredentials() => const AuthFailure(
        message: 'Invalid email or password.',
        code: 'INVALID_CREDENTIALS',
      );

  factory AuthFailure.sessionExpired() => const AuthFailure(
        message: 'Your session has expired. Please log in again.',
        code: 'SESSION_EXPIRED',
      );

  factory AuthFailure.unauthorized() => const AuthFailure(
        message: 'You are not authorized to perform this action.',
        code: 'UNAUTHORIZED',
      );

  factory AuthFailure.tokenRefreshFailed() => const AuthFailure(
        message: 'Failed to refresh authentication. Please log in again.',
        code: 'TOKEN_REFRESH_FAILED',
      );
}

// =============================================================================
// NOT FOUND FAILURES
// =============================================================================

/// Failure representing resource not found errors.
///
/// Use this when a requested resource doesn't exist, such as:
/// - Order not found
/// - User not found
/// - Shop not found
class NotFoundFailure extends Failure {
  /// The type of resource that was not found
  final String? resourceType;

  /// The ID of the resource that was not found
  final String? resourceId;

  const NotFoundFailure({
    required super.message,
    super.code,
    super.stackTrace,
    this.resourceType,
    this.resourceId,
  });

  /// Factory for creating a not found failure for a specific resource
  factory NotFoundFailure.forResource(String resourceType, String resourceId) =>
      NotFoundFailure(
        message: '$resourceType with ID $resourceId was not found.',
        code: 'NOT_FOUND',
        resourceType: resourceType,
        resourceId: resourceId,
      );

  @override
  List<Object?> get props => [...super.props, resourceType, resourceId];
}

// =============================================================================
// UNEXPECTED FAILURES
// =============================================================================

/// Failure representing unexpected/unknown errors.
///
/// Use this as a fallback for errors that don't fit other categories.
/// These errors should be logged for investigation.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure({
    super.message = 'An unexpected error occurred. Please try again.',
    super.code = 'UNEXPECTED_ERROR',
    super.stackTrace,
  });
}
