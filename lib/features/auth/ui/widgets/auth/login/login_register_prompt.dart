import 'package:flutter/material.dart';
 
class LoginRegisterPrompt extends StatelessWidget {
  final bool enabled;
  final VoidCallback onRegisterPressed;

  const LoginRegisterPrompt({
    super.key,
    required this.enabled,
    required this.onRegisterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('ليس لديك حساب؟', style: theme.textTheme.bodyMedium),
        TextButton(
          onPressed: enabled ? onRegisterPressed : null,
          child: const Text('إنشاء حساب'),
        ),
        // AuthFooter(
        //   message: "ليس لديك حساب ؟",
        //   actionText: "انقر هنا يبنيري ",
        //   onPressed: onRegisterPressed,
        // ),
      ],
    );
  }
}
