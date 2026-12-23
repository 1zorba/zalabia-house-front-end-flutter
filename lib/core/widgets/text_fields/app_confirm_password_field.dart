import 'package:flutter/material.dart';

class AppConfirmPasswordField extends StatelessWidget {
  final TextEditingController controller;
  final TextEditingController passwordController;

  final String? Function(String?)? validator;

  final bool obscureText;
  final VoidCallback? onToggleVisibility;
  final bool enabled;

  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  const AppConfirmPasswordField({
    super.key,
    required this.controller,
    required this.passwordController,
    this.validator,
    this.obscureText = true,
    this.onToggleVisibility,
    this.enabled = true,
    this.textInputAction = TextInputAction.done,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      autofillHints: const [AutofillHints.newPassword],
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: 'تأكيد كلمة المرور',
        prefixIcon: const Icon(Icons.lock_reset_outlined),
        suffixIcon: onToggleVisibility == null
            ? null
            : IconButton(
                onPressed: onToggleVisibility,
                icon: Icon(
                  obscureText
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                ),
              ),
      ),
    );
  }
}
