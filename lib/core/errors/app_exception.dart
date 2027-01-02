
class AppException implements Exception {
  final String message;
  final int? statusCode;
  final Object? errors;

  const AppException({
    required this.message,
    this.statusCode,
    this.errors,
  });

  @override
  String toString() => message;
}
