import 'package:zalabia_house/core/constants/api_constants.dart';
import 'package:zalabia_house/core/network/api_client.dart';
import 'package:zalabia_house/features/auth/data/models/auth_request_models.dart';
import 'package:zalabia_house/features/auth/data/models/auth_response_model.dart';
import 'package:zalabia_house/features/auth/data/models/login_model.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  // ============================================================
  // تسجيل حساب جديد
  // ============================================================

  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    final response = await _apiClient.post(
      ApiConstants.register,
      body: request.toJson(),
    );

    return RegisterResponseModel.fromJson(_toJsonMap(response));
  }

  // ============================================================
  // التحقق من البريد الإلكتروني
  // ============================================================

  Future<VerifyEmailResponseModel> verifyEmail(
    VerifyEmailRequestModel request,
  ) async {
    final response = await _apiClient.post(
      ApiConstants.verifyEmail,
      body: request.toJson(),
    );

    return VerifyEmailResponseModel.fromJson(_toJsonMap(response));
  }

  // ============================================================
  // تسجيل الدخول
  // ============================================================

  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final response = await _apiClient.post(
      ApiConstants.login,
      body: request.toJson(),
    );

    return LoginResponseModel.fromJson(_toJsonMap(response));
  }

  // ============================================================
  // تسجيل الخروج
  // ============================================================

  Future<Map<String, dynamic>> logout({required String token}) async {
    final response = await _apiClient.post(ApiConstants.logout, token: token);

    return _toJsonMap(response);
  }

  // ============================================================
  // جلب بيانات المستخدم الحالي
  // ============================================================

  Future<MeResponseModel> getCurrentUser({required String token}) async {
    final response = await _apiClient.get(ApiConstants.me, token: token);

    return MeResponseModel.fromJson(_toJsonMap(response));
  }

  // ============================================================
  // التأكد من أن استجابة API عبارة عن JSON Object
  // ============================================================

  Map<String, dynamic> _toJsonMap(dynamic response) {
    if (response is Map<String, dynamic>) {
      return response;
    }

    throw const FormatException(
      'استجابة الخادم غير متوافقة مع التنسيق المتوقع.',
    );
  }

  Future<UserModel> updateProfile({
    required String token,
    required String name,
    required String phone,
  }) async {
    final response = await _apiClient.put(
      ApiConstants.updateProfile,
      token: token,
      body: {'name': name.trim(), 'phone': phone.trim()},
    );

    final json = _toJsonMap(response);
    final data = json['data'];

    if (data is! Map<String, dynamic>) {
      throw const FormatException(
        'بيانات المستخدم غير موجودة في استجابة الخادم.',
      );
    }

    final user = data['user'];

    if (user is! Map<String, dynamic>) {
      throw const FormatException('تنسيق بيانات المستخدم غير صحيح.');
    }

    return UserModel.fromJson(user);
  }
}
