class ApiConstants {
  ApiConstants._();

  // Laravel Server
  static const String serverUrl = 'http://192.168.227.72:8000';

  // API
  static const String baseUrl = '$serverUrl/api/v1';

  // Storage
  static const String storageUrl = '$serverUrl/storage';

  // API Headers
  static const String accept = 'application/json';
  static const String contentType = 'application/json';

  // Timeout
  static const Duration connectionTimeout = Duration(seconds: 30);

  // Authentication Endpoints
  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
  static const String updateProfile = '/auth/profile';

  // Categories
  static const String categories = '/auth/getCategories';
}
