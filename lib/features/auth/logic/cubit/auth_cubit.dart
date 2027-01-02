import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/core/network/api_exception.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';
import 'package:zalabia_house/features/auth/data/repositories/auth_repository.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit(this._authRepository) : super(const AuthState());

  // ============================================================
  // التحقق من جلسة المستخدم عند تشغيل التطبيق
  // ============================================================

  Future<void> checkAuth() async {
    emit(const AuthState(status: AuthStatus.loading));

    try {
      final response = await _authRepository.getCurrentUser();

      if (response == null) {
        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }

      emit(AuthState(status: AuthStatus.authenticated, user: response.user));
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _authRepository.clearLocalSession();

        emit(const AuthState(status: AuthStatus.unauthenticated));
        return;
      }

      emit(AuthState(status: AuthStatus.failure, message: error.message));
    } catch (_) {
      emit(
        const AuthState(
          status: AuthStatus.failure,
          message: 'حدث خطأ أثناء التحقق من جلسة المستخدم.',
        ),
      );
    }
  }

  // ============================================================
  // تحديث المستخدم بعد نجاح تسجيل الدخول
  // ============================================================

  void setAuthenticated(UserModel user) {
    emit(AuthState(status: AuthStatus.authenticated, user: user));
  }

  // ============================================================
  // تسجيل الخروج
  // ============================================================

  Future<void> logout() async {
    emit(AuthState(status: AuthStatus.loading, user: state.user));

    try {
      await _authRepository.logout();

      emit(const AuthState(status: AuthStatus.unauthenticated));
    } catch (error) {
      // Repository يحذف التوكن محليًا حتى لو فشل طلب الخادم.
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          message: 'تم تسجيل الخروج محليًا، لكن تعذر تأكيده من الخادم.',
        ),
      );
    }
  }

  Future<UserModel> updateProfile({
    required String name,
    required String phone,
  }) async {
    final currentUser = state.user;

    if (currentUser == null) {
      throw StateError('لا يوجد مستخدم مسجل الدخول.');
    }

    emit(AuthState(status: AuthStatus.updatingProfile, user: currentUser));

    try {
      final updatedUser = await _authRepository.updateProfile(
        name: name,
        phone: phone,
      );

      emit(AuthState(status: AuthStatus.authenticated, user: updatedUser));

      return updatedUser;
    } catch (_) {
      emit(AuthState(status: AuthStatus.authenticated, user: currentUser));

      rethrow;
    }
  }
}
