import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/network/api_exception.dart';
import 'package:zalabia_house/features/auth/data/models/auth_request_models.dart';
import 'package:zalabia_house/features/auth/data/repositories/auth_repository.dart';

 
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final AuthRepository _authRepository;

  RegisterCubit(this._authRepository) : super(const RegisterState());

  // ============================================================
  // تسجيل حساب جديد وإرسال OTP
  // ============================================================

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(const RegisterState(status: RegisterStatus.loading));

    try {
      final request = RegisterRequestModel(
        name: name.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      final response = await _authRepository.register(request);

      emit(
        RegisterState(
          status: RegisterStatus.success,
          message: response.message,
          email: response.email,
          expiresAt: response.expiresAt,
        ),
      );
    } on ApiException catch (error) {
      emit(
        RegisterState(status: RegisterStatus.failure, message: error.message),
      );
    } catch (_) {
      emit(
        const RegisterState(
          status: RegisterStatus.failure,
          message: 'حدث خطأ غير متوقع أثناء إنشاء الحساب.',
        ),
      );
    }
  }

  // ============================================================
  // إعادة الحالة إلى البداية
  // ============================================================

  void reset() {
    emit(const RegisterState());
  }
}
