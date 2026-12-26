import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/network/api_exception.dart';
import 'package:zalabia_house/features/auth/data/models/login_model.dart';
import 'package:zalabia_house/features/auth/data/repositories/auth_repository.dart';

 
import 'auth_cubit.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;
  final AuthCubit _authCubit;

  LoginCubit({
    required AuthRepository authRepository,
    required AuthCubit authCubit,
  }) : _authRepository = authRepository,
       _authCubit = authCubit,
       super(const LoginState());

  // ============================================================
  // تسجيل الدخول
  // ============================================================

Future<void> login({required String email, required String password}) async {
    emit(const LoginState(status: LoginStatus.loading));

    try {
      final request = LoginRequestModel(
        email: email.trim(),
        password: password,
      );

      final response = await _authRepository.login(request);

      // لا نستدعي _authCubit.setAuthenticated هنا حتى لا ينتقل فوراً
      emit(
        LoginState(
          status: LoginStatus.success,
          user: response.user,
          message: response.message,
        ),
      );
    } on ApiException catch (error) {
      emit(LoginState(status: LoginStatus.failure, message: error.message));
    } catch (_) {
      emit(
        const LoginState(
          status: LoginStatus.failure,
          message: 'حدث خطأ غير متوقع أثناء تسجيل الدخول.',
        ),
      );
    }
  }

  /// تُستدعى عند ضغط زر "موافق" في SuccessDialog
  void confirmLogin() {
    if (state.user != null) {
      _authCubit.setAuthenticated(state.user!);
    }
  }
  // ============================================================
  // إعادة الحالة إلى البداية
  // ============================================================

  void reset() {
    emit(const LoginState());
  }
}
