import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A grid of color swatches for choosing a task's accent color.
///
/// Renders 8 preset colors as tappable squares. The currently [selectedColor]
/// shows a checkmark and a colored shadow to make the active selection obvious.
/// State is managed externally via [onSelect], keeping this widget stateless.
class TaskColorPicker extends StatelessWidget {
  /// The currently active color — used to render the selection indicator.
  final Color selectedColor;
  /// Called with the newly chosen [Color] when the user taps a swatch.
  final Function(Color) onSelect;

  const TaskColorPicker({
    super.key,
    required this.selectedColor,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    // Preset palette covering the app's brand colors plus common accent options
    final colors = [
      AppColors.primary,       // Blue
      AppColors.accent,        // Red
      AppColors.accentGreen,   // Green
      AppColors.accentAmber,   // Amber
      AppColors.accentPurple,  // Purple
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFFEC4899), // Pink
      const Color(0xFF64748B), // Slate grey
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: colors.map((c) {
        final isSelected = selectedColor == c;
        return GestureDetector(
          onTap: () => onSelect(c),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(12),
              // White border makes the selected swatch stand out from the background
              border: Border.all(
                color: isSelected ? Colors.white : Colors.transparent,
                width: 3,
              ),
              // Colored glow under the selected swatch for extra emphasis
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: c.withOpacity(0.5),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ]
                  : null,
            ),
            // Checkmark shown only on the active swatch
            child: isSelected
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 18)
                : null,
          ),
        );
      }).toList(),
    );
  }
}
