import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField({
    super.key,
    this.controller,
    this.value,
    required this.title,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.capitalization = false,
    this.readOnly = false,
    this.onChanged,
    this.maxLines,
    this.onTapOutside,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String? value;
  final String? Function(String? value)? validator;
  final String title;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool capitalization;
  final bool readOnly;
  final int? maxLines;
  final void Function(String value)? onChanged;
  final void Function(PointerDownEvent event)? onTapOutside;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? value : null,
      textCapitalization: capitalization ? TextCapitalization.words : TextCapitalization.none,
      readOnly: readOnly,
      validator: validator,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: title,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: onChanged,
      maxLines: maxLines,
      onTapOutside: onTapOutside,
      focusNode: focusNode,
    );
  }
}
