import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/route_names.dart';
import '../../../../core/di/injection_container.dart';
import '../../logic/cubit/verify_email_cubit.dart';
import '../../logic/cubit/verify_email_state.dart';

class VerifyEmailScreen extends StatelessWidget {
  final String email;

  const VerifyEmailScreen({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<VerifyEmailCubit>(),
      child: _VerifyEmailForm(email: email),
    );
  }
}

class _VerifyEmailForm extends StatefulWidget {
  final String email;

  const _VerifyEmailForm({required this.email});

  @override
  State<_VerifyEmailForm> createState() => _VerifyEmailFormState();
}

class _VerifyEmailFormState extends State<_VerifyEmailForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    if (!_formKey.currentState!.validate()) return;

    context.read<VerifyEmailCubit>().verifyEmail(
      email: widget.email,
      code: _codeController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد البريد الإلكتروني')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocConsumer<VerifyEmailCubit, VerifyEmailState>(
                listener: (context, state) {
                  if (state.status == VerifyEmailStatus.failure) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(
                            state.message ?? 'رمز التحقق غير صحيح.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                  }

                  if (state.status == VerifyEmailStatus.success) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        const SnackBar(
                          content: Text(
                            'تم تأكيد بريدك الإلكتروني بنجاح. يمكنك تسجيل الدخول الآن.',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );

                    context.go(RouteNames.login);
                  }
                },
                builder: (context, state) {
                  final isLoading = state.status == VerifyEmailStatus.loading;

                  return Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Icon(
                          Icons.mark_email_read_outlined,
                          size: 76,
                          color: Color(0xFF593829),
                        ),

                        const SizedBox(height: 24),

                        Text(
                          'تحقق من بريدك الإلكتروني',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 12),

                        Text(
                          'أرسلنا رمز تحقق مكونًا من 6 أرقام إلى:',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          widget.email,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: const Color(0xFF593829),
                                fontWeight: FontWeight.bold,
                              ),
                        ),

                        const SizedBox(height: 32),

                        TextFormField(
                          controller: _codeController,
                          enabled: !isLoading,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          textAlign: TextAlign.center,
                          textDirection: TextDirection.ltr,
                          maxLength: 6,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 12,
                          ),
                          autofillHints: const [AutofillHints.oneTimeCode],
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'رمز التحقق',
                            hintText: '000000',
                            counterText: '',
                            prefixIcon: Icon(Icons.password_outlined),
                          ),
                          validator: (value) {
                            final code = value?.trim() ?? '';

                            if (code.isEmpty) {
                              return 'يرجى إدخال رمز التحقق.';
                            }

                            if (!RegExp(r'^\d{6}$').hasMatch(code)) {
                              return 'يجب أن يتكون الرمز من 6 أرقام.';
                            }

                            return null;
                          },
                          onFieldSubmitted: (_) {
                            if (!isLoading) _verify();
                          },
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _verify,
                            child: isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('تأكيد البريد الإلكتروني'),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () => context.go(RouteNames.register),
                          child: const Text('العودة إلى إنشاء الحساب'),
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
