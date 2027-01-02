import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zalabia_house/features/auth/logic/cubit/auth_cubit.dart';
import 'package:zalabia_house/features/auth/logic/cubit/auth_state.dart';

 class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();

    final user = context.read<AuthCubit>().state.user;

    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    try {
      await context.read<AuthCubit>().updateProfile(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحديث بياناتك بنجاح.'),
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_getErrorMessage(error)),
        ),
      );
    }
  }

  String _getErrorMessage(Object error) {
    final message = error.toString();

    if (message.contains('phone')) {
      return 'رقم الهاتف مستخدم بالفعل أو غير صالح.';
    }

    if (message.contains('name')) {
      return 'الاسم المدخل غير صالح.';
    }

    if (message.contains('401')) {
      return 'انتهت جلسة الدخول، يرجى تسجيل الدخول مجددًا.';
    }

    return 'تعذر تحديث البيانات. حاول مرة أخرى.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تعديل البيانات'),
        centerTitle: true,
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final isLoading = state.status == AuthStatus.updatingProfile;

          return AbsorbPointer(
            absorbing: isLoading,
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'يمكنك تعديل اسمك ورقم هاتفك.',
                    style: theme.textTheme.bodyMedium,
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';

                      if (name.isEmpty) {
                        return 'يرجى إدخال الاسم.';
                      }

                      if (name.length < 3) {
                        return 'يجب ألا يقل الاسم عن 3 أحرف.';
                      }

                      if (name.length > 100) {
                        return 'الاسم طويل جدًا.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      labelText: 'رقم الهاتف',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final phone = value?.trim() ?? '';

                      if (phone.isEmpty) {
                        return 'يرجى إدخال رقم الهاتف.';
                      }

                      if (phone.length > 20) {
                        return 'رقم الهاتف طويل جدًا.';
                      }

                      return null;
                    },
                    onFieldSubmitted: (_) {
                      if (!isLoading) _updateProfile();
                    },
                  ),

                  const SizedBox(height: 28),

                  FilledButton(
                    onPressed: isLoading ? null : _updateProfile,
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('حفظ التعديلات'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}