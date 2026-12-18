import 'user_model.dart';

// ======================================================
// Register Response
// ======================================================

class RegisterResponseModel {
  final bool success;
  final String message;
  final String email;
  final DateTime expiresAt;
  final bool emailVerified;

  const RegisterResponseModel({
    required this.success,
    required this.message,
    required this.email,
    required this.expiresAt,
    required this.emailVerified,
  });

  factory RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;

    return RegisterResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      email: data['email'] as String,
      expiresAt: DateTime.parse(data['expires_at'] as String),
      emailVerified: data['email_verified'] as bool,
    );
  }
}

// ======================================================
// Verify Email Response
// ======================================================

class VerifyEmailResponseModel {
  final bool success;
  final String message;
  final bool emailVerified;
  final UserModel user;

  const VerifyEmailResponseModel({
    required this.success,
    required this.message,
    required this.emailVerified,
    required this.user,
  });

  factory VerifyEmailResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;

    return VerifyEmailResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      emailVerified: data['email_verified'] as bool,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}

// ======================================================
// Login Response
// ======================================================

class LoginResponseModel {
  final bool success;
  final String message;
  final String token;
  final UserModel user;

  const LoginResponseModel({
    required this.success,
    required this.message,
    required this.token,
    required this.user,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;

    return LoginResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      token: data['token'] as String,
      user: UserModel.fromJson(data['user'] as Map<String, dynamic>),
    );
  }
}

// ======================================================
// Current User Response (Me)
// ======================================================

class MeResponseModel {
  final bool success;
  final UserModel user;

  const MeResponseModel({required this.success, required this.user});

  factory MeResponseModel.fromJson(Map<String, dynamic> json) {
    return MeResponseModel(
      success: json['success'] as bool,
      user: UserModel.fromJson(json['data'] as Map<String, dynamic>),
    );
  }
}
