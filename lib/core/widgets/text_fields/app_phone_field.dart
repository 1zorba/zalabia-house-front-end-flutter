import 'package:flutter/material.dart';

class AppPhoneField extends StatelessWidget {
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final String label;
  final bool enabled;

  const AppPhoneField({
    super.key,
    required this.controller,
    this.validator,
    this.label = 'رقم الهاتف',
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      enabled: enabled,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.telephoneNumber],
      decoration: InputDecoration(
        labelText: label,
        hintText: 'أدخل رقم الهاتف',
        prefixIcon: const Icon(Icons.phone_outlined),
      ),
    );
  }
}
