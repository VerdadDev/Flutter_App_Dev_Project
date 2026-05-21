import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// A horizontal row of toggleable day buttons (Mon–Sun) for selecting which
/// days a repeating task should recur on.
///
/// State is managed externally: the parent passes [selectedDays] (the current
/// selection) and [onToggle] (called with the day string to add or remove).
/// This keeps the widget stateless and easy to integrate into any form.
class RepeatDaysSelector extends StatelessWidget {
  /// Currently selected days, e.g. `['Mon', 'Wed', 'Fri']`.
  final List<String> selectedDays;
  /// Called with the day label when the user taps a button. The parent is
  /// responsible for adding or removing the value from [selectedDays].
  final Function(String) onToggle;

  const RepeatDaysSelector({
    super.key,
    required this.selectedDays,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: days.map((day) {
        final selected = selectedDays.contains(day);
        return GestureDetector(
          onTap: () => onToggle(day),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              // Filled when selected, faint tint when not
              color: selected
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                // Show only the first letter of the day name to save space
                day.substring(0, 1),
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  // White text on filled button, primary color on ghost button
                  color: selected ? Colors.white : AppColors.primary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
