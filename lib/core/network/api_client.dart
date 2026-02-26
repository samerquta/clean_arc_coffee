/// API Client Singleton
///
/// This module provides a centralized HTTP client configuration using the Singleton pattern.
///
/// **Singleton Pattern Benefits:**
///
/// 1. **Single Instance**: Ensures only one Dio instance exists throughout the app,
///    preventing resource waste and ensuring consistent configuration.
///
/// 2. **Global Access Point**: Any data source can access the same configured client.
///
/// 3. **Lazy Initialization**: The instance is created only when first accessed.
///
/// 4. **Centralized Configuration**: All HTTP settings (base URL, timeouts, interceptors)
///    are defined in one place.
///
/// **Usage:**
/// ```dart
/// final apiClient = ApiClient.instance;
/// final response = await apiClient.get('/shops');
/// ```
///
/// **Why a Private Constructor?**
///
/// The private constructor (`ApiClient._internal()`) prevents external instantiation.
/// This enforces that all code uses the same `ApiClient.instance`.
library;

import 'package:dio/dio.dart';

/// Custom exceptions for API errors.
class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  const ServerException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ServerException: $message (status: $statusCode)';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException({this.message = 'Network error occurred'});

  @override
  String toString() => 'NetworkException: $message';
}

class CacheException implements Exception {
  final String message;

  const CacheException({this.message = 'Cache error occurred'});

  @override
  String toString() => 'CacheException: $message';
}

/// Singleton API Client wrapping Dio with base configuration.
///
/// **Single Responsibility**: This class is ONLY responsible for:
/// - HTTP client configuration
/// - Request/response logging
/// - Error transformation
///
/// It does NOT:
/// - Parse business objects (that's the data source's job)
/// - Handle business logic (that's the repository's job)
/// - Manage caching (that's the local data source's job)
class ApiClient {
  // Private static instance (lazy initialization)
  static ApiClient? _instance;

  // Internal Dio instance
  late final Dio _dio;

  // Base URL for all API requests
  static const String baseUrl = 'https://api.coffeepick.com';

  // Private constructor - prevents external instantiation
  ApiClient._internal() {
    _dio = Dio(_createBaseOptions());
    _setupInterceptors();
  }

  /// Returns the singleton instance of ApiClient.
  ///
  /// Creates the instance on first access (lazy initialization).
  static ApiClient get instance {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  /// Provides direct access to Dio for advanced use cases.
  Dio get dio => _dio;

  /// Creates base options for Dio.
  BaseOptions _createBaseOptions() {
    return BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    );
  }

  /// Sets up interceptors for logging, auth, and error handling.
  void _setupInterceptors() {
    // Logging interceptor (only in debug mode)
    _dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        requestHeader: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        logPrint: (log) => print('[API] $log'),
      ),
    );

    // Authentication interceptor
    _dio.interceptors.add(_AuthInterceptor());

    // Error handling interceptor
    _dio.interceptors.add(_ErrorInterceptor());
  }

  /// Sets the authentication token for API requests.
  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  /// Clears the authentication token.
  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }

  // ===========================================================================
  // HTTP Methods - Convenience wrappers with error handling
  // ===========================================================================

  /// Performs a GET request.
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Performs a POST request.
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Performs a PUT request.
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Performs a DELETE request.
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }

  /// Transforms DioException into app-specific exceptions.
  Exception _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkException(message: 'Connection timed out');

      case DioExceptionType.connectionError:
        return const NetworkException(message: 'No internet connection');

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final message = _extractErrorMessage(error.response);
        return ServerException(
          message: message,
          statusCode: statusCode,
          data: error.response?.data,
        );

      case DioExceptionType.cancel:
        return const NetworkException(message: 'Request was cancelled');

      default:
        return ServerException(
          message: error.message ?? 'Unknown error occurred',
        );
    }
  }

  /// Extracts error message from API response.
  String _extractErrorMessage(Response? response) {
    if (response?.data == null) return 'Unknown error occurred';

    final data = response!.data;
    if (data is Map<String, dynamic>) {
      return data['message'] as String? ??
          data['error'] as String? ??
          'Server error occurred';
    }

    return 'Server error occurred';
  }
}

// =============================================================================
// INTERCEPTORS
// =============================================================================

/// Authentication interceptor for adding/refreshing tokens.
class _AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // Token is already set in headers via setAuthToken()
    // This interceptor can be extended for token refresh logic
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Handle 401 Unauthorized - could trigger token refresh
    if (err.response?.statusCode == 401) {
      // TODO: Implement token refresh logic
      // For now, just pass the error through
    }
    handler.next(err);
  }
}

/// Error handling interceptor for logging and transformation.
class _ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Log error details
    print('[API ERROR] ${err.type}: ${err.message}');
    print('[API ERROR] URL: ${err.requestOptions.uri}');
    if (err.response != null) {
      print('[API ERROR] Status: ${err.response?.statusCode}');
      print('[API ERROR] Data: ${err.response?.data}');
    }

    handler.next(err);
  }
}
