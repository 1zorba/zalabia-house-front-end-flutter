import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:zalabia_house/app/route_names.dart';
import 'package:zalabia_house/core/di/injection_container.dart';
import 'package:zalabia_house/core/widgets/app_button.dart';
import 'package:zalabia_house/features/auth/logic/cubit/login_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/login_state.dart';
import 'package:zalabia_house/features/auth/ui/widgets/error_toast.dart';
import 'package:zalabia_house/features/auth/ui/widgets/success_toast.dart';

import '../widgets/auth/login/login_header.dart';
import '../widgets/auth/login/login_email_field.dart';
import '../widgets/auth/login/login_password_field.dart';
import '../widgets/auth/login/login_submit_button.dart';
import '../widgets/auth/login/login_register_prompt.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const _LoginForm(),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    context.read<LoginCubit>().login(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _obscurePassword = !_obscurePassword;
    });
  }

  void _navigateToRegister() {
    context.push(RouteNames.register);
  }

  void _showErrorMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<LoginCubit, LoginState>(
                listener: (context, state) {
                  if (state.status == LoginStatus.failure) {
                    // ErrorToast.show(context, 'كلمة المرور غير صحيحة');
                   }
                },
                builder: (context, state) {
                  final isLoading = state.status == LoginStatus.loading;

                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 24),

                        const LoginHeader(),

                        const SizedBox(height: 36),

                        LoginEmailField(
                          controller: _emailController,
                          enabled: !isLoading,
                        ),

                        const SizedBox(height: 18),

                        LoginPasswordField(
                          controller: _passwordController,
                          enabled: !isLoading,
                          obscurePassword: _obscurePassword,
                          onToggleVisibility: _togglePasswordVisibility,
                          onSubmitted: (_) {
                            if (!isLoading) _login();
                          },
                        ),

                        const SizedBox(height: 28),
                        BlocConsumer<LoginCubit, LoginState>(
                          listenWhen: (previous, current) =>
                              previous.status != current.status,
                          listener: (context, state) {
                            if (state.status == LoginStatus.success) {
                              SuccessDialog.show(
                                context,
                                state.message ??
                                    'تم تسجيل الدخول بنجاح، أهلاً بك.',
                                onConfirm: () {
                                  // الآن فقط نُحدّث AuthCubit لينتقل بسلاسة إلى الصفحة الرئيسية
                                  context.read<LoginCubit>().confirmLogin();
                                },
                              );
                            } else if (state.status == LoginStatus.failure) {
                              ErrorToast.show(
                                context,
                                state.message ?? 'حدث خطأ أثناء تسجيل الدخول.',
                              );
                            }
                          },
                          builder: (context, state) {
                            final isLoading =
                                state.status == LoginStatus.loading;

                            return AppButton(
                              title: 'تسجيل الدخول',
                              isLoading: isLoading,
                              onPressed: isLoading ? null : _login,
                            );
                          },
                        ),

                        const SizedBox(height: 20),

                        LoginRegisterPrompt(
                          enabled: !isLoading,
                          onRegisterPressed: _navigateToRegister,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
