import 'package:equatable/equatable.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';

enum VerifyEmailStatus { initial, loading, success, failure }

class VerifyEmailState extends Equatable {
  final VerifyEmailStatus status;
  final String? message;
  final UserModel? user;

  const VerifyEmailState({
    this.status = VerifyEmailStatus.initial,
    this.message,
    this.user,
  });

  @override
  List<Object?> get props => [status, message, user];
}
