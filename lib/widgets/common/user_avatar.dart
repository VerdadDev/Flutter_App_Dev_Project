import 'dart:io';
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Displays a rounded avatar for the current user.
///
/// When a valid [avatarPath] is provided, the image at that local file-system
/// path is shown. Otherwise a gradient container with a person icon is used as
/// a placeholder, matching the style used on [ProfilePage] and [AccountPage].
///
/// [size] controls both width and height; [radius] controls the corner rounding.
class UserAvatar extends StatelessWidget {
  /// Absolute file-system path to the avatar image. Pass an empty string to
  /// show the default gradient placeholder.
  final String avatarPath;
  final double size;
  final double radius;

  const UserAvatar({
    super.key,
    required this.avatarPath,
    this.size = 44,
    this.radius = 14,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhoto = avatarPath.isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: hasPhoto
            // Load the image from the local file system (captured via image_picker)
            ? Image.file(File(avatarPath), fit: BoxFit.cover)
            // Fallback placeholder — gradient + person icon
            : Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primaryLight],
                  ),
                ),
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.white,
                  size: size * 0.55, // scale icon proportionally with container
                ),
              ),
      ),
    );
  }
}
