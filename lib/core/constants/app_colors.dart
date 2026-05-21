import 'package:flutter/material.dart';

/// Central color palette for the StudyList app.
///
/// All widgets should reference these constants instead of inline hex values
/// so a brand color change only requires edits here.
class AppColors {
  // ── Primary Brand ─────────────────────────────────────────────────────────
  static const primary      = Color(0xFF4F6CF7); // Main blue — buttons, active states
  static const primaryLight = Color(0xFF7B95FF); // Lighter variant — gradients
  static const primaryDark  = Color(0xFF2D4FE8); // Darker variant — gradient start

  // ── Accent ────────────────────────────────────────────────────────────────
  static const accent        = Color(0xFFFF6B6B); // Red — delete actions, errors
  static const accentGreen   = Color(0xFF22C55E); // Completed tasks, success states
  static const accentAmber   = Color(0xFFF59E0B); // Warnings, pending indicators
  static const accentPurple  = Color(0xFFA855F7); // Extra task color option

  // ── Backgrounds ───────────────────────────────────────────────────────────
  static const background     = Color(0xFFF4F6FD); // Light mode page background
  static const backgroundDark = Color(0xFF0F1117); // Dark mode page background
  static const surface        = Color(0xFFFFFFFF); // Light mode card/surface
  static const surfaceDark    = Color(0xFF1C1F2E); // Dark mode surface
  static const cardDark       = Color(0xFF252838); // Dark mode elevated card

  // ── Text ──────────────────────────────────────────────────────────────────
  static const textPrimary   = Color(0xFF0F1117); // Primary body text
  static const textSecondary = Color(0xFF6B7280); // Subtitles, hints
  static const textDisabled  = Color(0xFFB0B8C4); // Struck-through / inactive
  static const textOnPrimary = Color(0xFFFFFFFF); // Text on coloured buttons

  // ── Borders & Dividers ────────────────────────────────────────────────────
  static const border     = Color(0xFFE5E7EB); // Light mode dividers/outlines
  static const borderDark = Color(0xFF2E3248); // Dark mode dividers/outlines

  // ── Category Colors ───────────────────────────────────────────────────────
  // Each category has a dedicated color used consistently in task cards and
  // badges. These also appear as preset options in [TaskColorPicker].
  static const schedule   = Color(0xFF4F6CF7); // Schedule → primary blue
  static const assignment = Color(0xFFFF6B6B); // Assignment → red
  static const activity   = Color(0xFF22C55E); // Activity → green
  static const project    = Color(0xFFF59E0B); // Project → amber
}
