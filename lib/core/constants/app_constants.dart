// TODO: Define app-wide constants
// This file should include:
// - API endpoints
// - App configuration values
// - String constants
// - Duration constants

class AppConstants {
  // API
  static const String baseUrl = 'https://api.example.com';
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // TODO: Add your constants here
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Pagination
  static const int defaultPageSize = 20;

  // App Info
  static const String appName = 'Coffee App';
}
