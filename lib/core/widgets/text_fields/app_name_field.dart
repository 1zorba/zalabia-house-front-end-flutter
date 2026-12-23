import 'package:flutter/material.dart';

class AppNameField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final String? hint;
  final bool enabled;

  const AppNameField({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'الاسم',
    this.hint,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      enabled: enabled,
      keyboardType: TextInputType.name,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.name],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint ?? 'أدخل $label',
        prefixIcon: const Icon(Icons.person_outline),
      ),
    );
  }
}
