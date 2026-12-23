import 'package:flutter/material.dart';

class AuthFooter extends StatelessWidget {
  final String message;
  final String actionText;
  final VoidCallback? onPressed;
  final bool enabled;

  const AuthFooter({
    super.key,
    required this.message,
    required this.actionText,
    required this.onPressed,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        TextButton(
          onPressed: enabled ? onPressed : null,
          child: Text(actionText, style: textTheme.labelLarge),
        ),
        Text(message, style: textTheme.bodyMedium),
      ],
    );
  }
}
