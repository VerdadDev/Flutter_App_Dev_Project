import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A styled [TextField] wrapper with built-in password-visibility toggle.
///
/// Used across all auth forms (login, register, account) to ensure a
/// consistent look. When [obscureText] is `true`, a show/hide eye icon
/// appears in the suffix that toggles character masking.
class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  /// When `true`, input is masked and a visibility-toggle icon is shown.
  final bool obscureText;
  final IconData? prefixIcon;
  final TextInputType keyboardType;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.prefixIcon,
    this.keyboardType = TextInputType.text,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  /// Tracks whether the password is currently hidden. Starts hidden (`true`).
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      // Only mask input when the prop is set AND the user hasn't toggled visible
      obscureText: widget.obscureText && _obscure,
      keyboardType: widget.keyboardType,
      style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon,
                color: AppColors.textSecondary, size: 20)
            : null,
        // Only render the toggle button for password fields
        suffixIcon: widget.obscureText
            ? IconButton(
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );
  }
}
