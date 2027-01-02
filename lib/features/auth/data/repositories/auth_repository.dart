import 'package:zalabia_house/core/storage/secure_storage_service.dart';
import 'package:zalabia_house/features/auth/data/models/auth_request_models.dart';
import 'package:zalabia_house/features/auth/data/models/auth_response_model.dart';
import 'package:zalabia_house/features/auth/data/models/login_model.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';
import 'package:zalabia_house/features/auth/data/services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;
  final SecureStorageService _secureStorage;

  AuthRepository({
    required AuthService authService,
    required SecureStorageService secureStorage,
  }) : _authService = authService,
       _secureStorage = secureStorage;

  // ============================================================
  // تسجيل حساب جديد
  // ============================================================

  Future<RegisterResponseModel> register(RegisterRequestModel request) async {
    return await _authService.register(request);
  }

  // ============================================================
  // التحقق من البريد الإلكتروني
  // ============================================================

  Future<VerifyEmailResponseModel> verifyEmail(
    VerifyEmailRequestModel request,
  ) async {
    return await _authService.verifyEmail(request);
  }

  // ============================================================
  // تسجيل الدخول وحفظ التوكن
  // ============================================================

  Future<LoginResponseModel> login(LoginRequestModel request) async {
    final response = await _authService.login(request);

    await _secureStorage.saveToken(response.token);

    return response;
  }

  // ============================================================
  // تسجيل الخروج وحذف التوكن
  // ============================================================

  Future<void> logout() async {
    final token = await _secureStorage.getToken();

    if (token == null || token.isEmpty) {
      return;
    }

    try {
      await _authService.logout(token: token);
    } finally {
      await _secureStorage.deleteToken();
    }
  }

  // ============================================================
  // جلب المستخدم الحالي
  // ============================================================

  Future<MeResponseModel?> getCurrentUser() async {
    final token = await _secureStorage.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }

    return _authService.getCurrentUser(token: token);
  }

  // ============================================================
  // التحقق من وجود توكن محفوظ
  // ============================================================

  Future<bool> hasToken() async {
    final token = await _secureStorage.getToken();

    return token != null && token.isNotEmpty;
  }

  Future<void> clearLocalSession() async {
    await _secureStorage.deleteToken();
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
  }) async {
    final token = await _secureStorage.getToken();

    if (token == null || token.isEmpty) {
      throw StateError('انتهت جلسة الدخول. يرجى تسجيل الدخول مجددًا.');
    }

    return _authService.updateProfile(token: token, name: name, phone: phone);
  }
}
