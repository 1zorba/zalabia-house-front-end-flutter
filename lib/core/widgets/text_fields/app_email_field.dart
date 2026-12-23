import 'package:flutter/material.dart';

class AppEmailField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final bool enabled;

  const AppEmailField({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'البريد الإلكتروني',
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      enabled: enabled,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.email],
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: label,
        hintText: 'example@email.com',
        prefixIcon: const Icon(Icons.email_outlined),
      ),
    );
  }
}
