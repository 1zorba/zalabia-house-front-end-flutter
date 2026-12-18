
class ApiConstants {
  ApiConstants._();

  // Base URL
  // استبدل IP بعنوان جهاز الكمبيوتر الذي يعمل عليه Laravel.
  static const String baseUrl =
      'http://192.168.50.72:8000/api/v1';

  // API Headers
  static const String accept = 'application/json';
  static const String contentType = 'application/json';

  // Timeout
  static const Duration connectionTimeout =
      Duration(seconds: 130);

  static const Duration receiveTimeout =
      Duration(seconds: 130);

  // Authentication Endpoints
  static const String register = '/auth/register';
  static const String verifyEmail = '/auth/verify-email';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String me = '/auth/me';
}
