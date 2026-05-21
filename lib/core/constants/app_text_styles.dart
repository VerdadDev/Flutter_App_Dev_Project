import 'package:flutter/material.dart';

/// Shared [TextStyle] presets used across the app.
///
/// Widgets that need themed text should prefer [Theme.of(context).textTheme]
/// for styles defined in [AppTheme]. These constants are for one-off overrides
/// or for contexts where a [BuildContext] is not available.
class AppTextStyles {
  /// Large section headings (e.g. page titles, card headers).
  static const heading = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

  /// Sub-section labels (e.g. form section titles, card sub-headers).
  static const subheading = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
}
