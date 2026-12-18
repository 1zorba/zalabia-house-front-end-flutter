import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_exception.dart';

import '../../data/models/auth_request_models.dart';
import '../../data/repositories/auth_repository.dart';

import 'verify_email_state.dart';

class VerifyEmailCubit extends Cubit<VerifyEmailState> {
  final AuthRepository _authRepository;

  VerifyEmailCubit(this._authRepository) : super(const VerifyEmailState());

  // ============================================================
  // التحقق من رمز البريد الإلكتروني
  // ============================================================

  Future<void> verifyEmail({
    required String email,
    required String code,
  }) async {
    emit(const VerifyEmailState(status: VerifyEmailStatus.loading));

    try {
      final request = VerifyEmailRequestModel(
        email: email.trim().toLowerCase(),
        code: code.trim(),
      );

      final response = await _authRepository.verifyEmail(request);

      emit(
        VerifyEmailState(
          status: VerifyEmailStatus.success,
          message: response.message,
          user: response.user,
        ),
      );
    } on ApiException catch (error) {
      String message = error.message;

      final errors = error.errors;

      if (errors is Map && errors['code'] is List) {
        final codeErrors = errors['code'] as List;

        if (codeErrors.isNotEmpty) {
          message = codeErrors.first.toString();
        }
      }

      emit(
        VerifyEmailState(status: VerifyEmailStatus.failure, message: message),
      );
    } catch (_) {
      emit(
        const VerifyEmailState(
          status: VerifyEmailStatus.failure,
          message: 'حدث خطأ غير متوقع أثناء التحقق من الرمز.',
        ),
      );
    }
  }

  // ============================================================
  // إعادة الحالة
  // ============================================================

  void reset() {
    emit(const VerifyEmailState());
  }
}
