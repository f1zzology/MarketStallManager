import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.errorText,
    this.keyboardType = TextInputType.text,
    this.isEnabled = true,
    this.prefixIcon,
    this.onChanged,
  });

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final TextInputType keyboardType;
  final bool isEnabled;
  final IconData? prefixIcon;
  final ValueChanged<String>? onChanged;

  OutlineInputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: isEnabled,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: const TextStyle(
        fontSize: 14,
        color: Colors.black,
      ),
      decoration: InputDecoration(
        labelText: prefixIcon == null ? label : null,
        hintText: prefixIcon != null ? label : null,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18) : null,
        prefixIconColor: Colors.black54,
        errorText: errorText,
        filled: true,
        fillColor: isEnabled ? Colors.white : Colors.black12,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 13,
        ),
        isDense: true,
        labelStyle: const TextStyle(color: Colors.black54),
        floatingLabelStyle: const TextStyle(color: Colors.black),
        hintStyle: const TextStyle(color: Colors.black54),
        errorStyle: const TextStyle(color: Colors.red),
        enabledBorder: _border(Colors.black26),
        disabledBorder: _border(Colors.black12),
        focusedBorder: _border(Colors.black),
        errorBorder: _border(Colors.red),
        focusedErrorBorder: _border(Colors.red),
        border: _border(Colors.black26),
      ),
    );
  }
}
