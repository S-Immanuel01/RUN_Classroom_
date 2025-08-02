import 'package:flutter/material.dart';

class TextEditingField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hintText;
  final bool isDisplayName;
  final Icon icon;
  final bool? isPassword;
  const TextEditingField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isDisplayName = false,
    required this.label,
    required this.icon,
    this.isPassword = false,
  });
  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        label: Text(label),
        hintText: hintText,
        fillColor: Colors.white,
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        contentPadding: EdgeInsets.symmetric(vertical: 20),
        prefixIcon: icon,
      ),
      textCapitalization:
          isDisplayName
              ? TextCapitalization.sentences
              : TextCapitalization.none,
      obscureText: isPassword!,
      onChanged: (value) => controller.text = value,
    );
  }
}
