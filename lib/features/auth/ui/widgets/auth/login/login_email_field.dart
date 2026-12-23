import 'package:flutter/material.dart';
import 'package:zalabia_house/core/theme/app_colors.dart';

class LoginEmailField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;

  const LoginEmailField({
    super.key,
    required this.controller,
    required this.enabled,
  });

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }

    final emailPattern = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailPattern.hasMatch(email)) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username, AutofillHints.email],
      validator: _validateEmail,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,

      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: colors.onSurface,
      ),

      decoration: InputDecoration(
        labelText: 'البريد الإلكتروني',
        hintText: 'example@email.com',
        hintTextDirection: TextDirection.ltr,

        prefixIcon: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.alternate_email_rounded,
            color: AppColors.primary,
            size: 21,
          ),
        ),

        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, child) {
            if (value.text.isEmpty || !enabled) {
              return const SizedBox.shrink();
            }

            return IconButton(
              tooltip: 'مسح البريد الإلكتروني',
              onPressed: controller.clear,
              icon: Icon(
                Icons.close_rounded,
                color: colors.onSurfaceVariant,
                size: 20,
              ),
            );
          },
        ),
      ),
    );
  }
}
