import 'package:equatable/equatable.dart';

enum RegisterStatus { initial, loading, success, failure }

class RegisterState extends Equatable {
  final RegisterStatus status;
  final String? message;
  final String? email;
  final DateTime? expiresAt;

  const RegisterState({
    this.status = RegisterStatus.initial,
    this.message,
    this.email,
    this.expiresAt,
  });

  @override
  List<Object?> get props => [status, message, email, expiresAt];
}
