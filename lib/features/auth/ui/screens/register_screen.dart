import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:zalabia_house/app/route_names.dart';
import 'package:zalabia_house/core/di/injection_container.dart';
import 'package:zalabia_house/core/widgets/app_button.dart';
import 'package:zalabia_house/core/widgets/app_text_field.dart';
import 'package:zalabia_house/core/widgets/auth_footer_prompt.dart';
import 'package:zalabia_house/core/widgets/text_fields/app_confirm_password_field.dart';
import 'package:zalabia_house/core/widgets/text_fields/app_password_field.dart';
import 'package:zalabia_house/core/widgets/text_fields/app_phone_field.dart';
import 'package:zalabia_house/features/auth/logic/cubit/register_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/register_state.dart';
import 'package:zalabia_house/features/auth/ui/widgets/auth/register/register_header.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: const _RegisterForm(),
    );
  }
}

class _RegisterForm extends StatefulWidget {
  const _RegisterForm();

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() {
    final isValid = _formKey.currentState?.validate() ?? false;

    if (!isValid) return;

    context.read<RegisterCubit>().register(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
      passwordConfirmation: _confirmPasswordController.text,
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _handleRegisterState(BuildContext context, RegisterState state) {
    if (state.status == RegisterStatus.failure) {
      _showMessage(state.message ?? 'تعذر إنشاء الحساب.');
    }

    if (state.status == RegisterStatus.success) {
      final email = state.email;

      if (email == null || email.isEmpty) {
        _showMessage(
          'تم إرسال الطلب، لكن لم يصل البريد الإلكتروني في الاستجابة.',
        );
        return;
      }

      context.go(
        '${RouteNames.verifyEmail}?email=${Uri.encodeQueryComponent(email)}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,

      appBar: AppBar(title: const Text('إنشاء حساب'), centerTitle: true),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),

              child: BlocConsumer<RegisterCubit, RegisterState>(
                listener: _handleRegisterState,

                builder: (context, state) {
                  final isLoading = state.status == RegisterStatus.loading;

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 30,
                    ),

                    decoration: BoxDecoration(
                      color: colorScheme.surface,

                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(65),
                        bottomLeft: Radius.circular(65),
                        bottomRight: Radius.circular(24),
                      ),

                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.12),
                      ),

                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.07),
                          blurRadius: 28,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),

                    child: AutofillGroup(
                      child: Form(
                        key: _formKey,

                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,

                          children: [
                            const RegisterHeader(),

                            const SizedBox(height: 32),

                            // الاسم
                            AppTextField(
                              controller: _nameController,
                              label: 'الاسم الكامل',
                              prefixIcon: Icons.person_outline,
                              enabled: !isLoading,
                              textCapitalization: TextCapitalization.words,
                              autofillHints: const [AutofillHints.name],
                              validator: (value) {
                                final name = value?.trim() ?? '';

                                if (name.isEmpty) {
                                  return 'يرجى إدخال الاسم.';
                                }

                                if (name.length < 3) {
                                  return 'الاسم قصير جدًا.';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 18),

                            // البريد الإلكتروني
                            AppTextField(
                              controller: _emailController,
                              label: 'البريد الإلكتروني',
                              prefixIcon: Icons.email_outlined,
                              keyboardType: TextInputType.emailAddress,
                              enabled: !isLoading,
                              autofillHints: const [AutofillHints.email],
                              validator: (value) {
                                final email = value?.trim() ?? '';

                                if (email.isEmpty) {
                                  return 'يرجى إدخال البريد الإلكتروني.';
                                }

                                if (!RegExp(
                                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                                ).hasMatch(email)) {
                                  return 'البريد الإلكتروني غير صالح.';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 18),

                            // الهاتف
                            AppPhoneField(
                              controller: _phoneController,
                              label: 'رقم الهاتف',
                              enabled: !isLoading,
                              validator: (value) {
                                final phone = value?.trim() ?? '';

                                if (phone.isEmpty) {
                                  return 'يرجى إدخال رقم الهاتف.';
                                }

                                if (phone.length < 7) {
                                  return 'رقم الهاتف غير صالح.';
                                }

                                return null;
                              },
                            ),
                            const SizedBox(height: 18),

                            // كلمة المرور
                            AppPasswordField(
                              controller: _passwordController,
                              label: 'كلمة المرور',
                              enabled: !isLoading,
                              obscureText: _obscurePassword,
                              onToggleVisibility: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'يرجى إدخال كلمة المرور.';
                                }

                                if (value.length < 8) {
                                  return 'كلمة المرور يجب ألا تقل عن 8 أحرف.';
                                }

                                return null;
                              },
                            ),

                            const SizedBox(height: 18),

                            // تأكيد كلمة المرور
                            AppConfirmPasswordField(
                              controller: _confirmPasswordController,

                              enabled: !isLoading,
                              obscureText: _obscureConfirmPassword,
                              onToggleVisibility: () {
                                setState(() {
                                  _obscureConfirmPassword =
                                      !_obscureConfirmPassword;
                                });
                              },
                              onSubmitted: (_) {
                                if (!isLoading) _register();
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'يرجى تأكيد كلمة المرور.';
                                }

                                if (value != _passwordController.text) {
                                  return 'كلمتا المرور غير متطابقتين.';
                                }

                                return null;
                              },
                              passwordController: _passwordController,
                            ),

                            const SizedBox(height: 28),
                            AppButton(
                              title: 'إنشاء الحساب',
                              isLoading: isLoading,
                              onPressed: _register,
                            ),

                            const SizedBox(height: 18),

                            AuthFooter(
                              message: 'لديك حساب بالفعل؟',
                              actionText: 'تسجيل الدخول',
                              enabled: !isLoading,
                              onPressed: () => context.go(RouteNames.login),
                            ),
                          ],
                        ),
                      ),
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
