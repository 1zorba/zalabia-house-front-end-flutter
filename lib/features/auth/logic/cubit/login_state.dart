import 'package:equatable/equatable.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';

 
enum LoginStatus { initial, loading, success, failure }

class LoginState extends Equatable {
  final LoginStatus status;
  final UserModel? user;
  final String? message;

  const LoginState({
    this.status = LoginStatus.initial,
    this.user,
    this.message,
  });

  @override
  List<Object?> get props => [status, user, message];
}
