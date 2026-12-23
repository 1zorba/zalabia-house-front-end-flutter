import 'package:flutter/material.dart';
import 'package:zalabia_house/core/theme/app_colors.dart';

class LoginPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final bool obscurePassword;
  final VoidCallback onToggleVisibility;
  final ValueChanged<String> onSubmitted;

  const LoginPasswordField({
    super.key,
    required this.controller,
    required this.enabled,
    required this.obscurePassword,
    required this.onToggleVisibility,
    required this.onSubmitted,
  });

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (value.trim().isEmpty) {
      return 'كلمة المرور لا يمكن أن تكون فارغة';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return TextFormField(
      controller: controller,
      obscureText: obscurePassword,
      enabled: enabled,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: onSubmitted,
      validator: _validatePassword,

      style: theme.textTheme.bodyLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
        color: colors.onSurface,
      ),

      decoration: InputDecoration(
        labelText: 'كلمة المرور',
        hintText: 'أدخل كلمة المرور',

        prefixIcon: Container(
          margin: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.lock_outline_rounded,
            color: AppColors.primary,
            size: 21,
          ),
        ),

        suffixIcon: IconButton(
          tooltip: obscurePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
          onPressed: enabled ? onToggleVisibility : null,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            transitionBuilder: (child, animation) {
              return ScaleTransition(scale: animation, child: child);
            },
            child: Icon(
              obscurePassword
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              key: ValueKey(obscurePassword),
              color: enabled ? colors.primary : colors.onSurfaceVariant,
              size: 21,
            ),
          ),
        ),
      ),
    );
  }
}
