import 'package:equatable/equatable.dart';
import 'package:zalabia_house/features/auth/data/models/user_model.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  updatingProfile,
  unauthenticated,
  failure,
}

class AuthState extends Equatable {
  final AuthStatus status;
  final UserModel? user;
  final String? message;

  const AuthState({this.status = AuthStatus.initial, this.user, this.message});

  @override
  List<Object?> get props => [status, user, message];
}
