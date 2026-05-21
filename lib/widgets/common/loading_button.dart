import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A full-width [FilledButton] that shows a [CircularProgressIndicator] and
/// disables itself while [isLoading] is `true`.
///
/// Used on all forms that make async calls (login, register, save task) to
/// prevent double-submission and give visual feedback during the network
/// request.
class LoadingButton extends StatelessWidget {
  final String text;
  /// When `true`, replaces the label with a spinner and disables the button.
  final bool isLoading;
  final VoidCallback? onPressed;
  /// Optional override for the button's background color; defaults to
  /// [AppColors.primary].
  final Color? color;

  const LoadingButton({
    super.key,
    required this.text,
    required this.isLoading,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        // Passing null to onPressed disables the button automatically
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color ?? AppColors.primary,
          // Slightly transparent version keeps the button shape visible while
          // disabled so layout doesn't shift
          disabledBackgroundColor: (color ?? AppColors.primary).withOpacity(0.6),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                text,
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}
