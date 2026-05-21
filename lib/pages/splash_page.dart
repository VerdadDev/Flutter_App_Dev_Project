import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';

import '../providers/task_provider.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../core/constants/app_colors.dart';

/// The first screen shown on every launch.
///
/// Responsibilities:
///  1. Plays a brief scale + fade animation while the app checks auth state.
///  2. Loads tasks from the local database regardless of auth state (both
///     authenticated users and guests may have locally saved tasks).
///  3. Routes to [HomePage] if a Firebase session exists, or [LoginPage]
///     otherwise.
///
/// The 1 500 ms delay is intentional: it ensures the animation has time to
/// complete before the navigation transition fires, giving the app a polished
/// feel without a jarring flash.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  /// Scales the logo from 70 % to 100 % with an overshoot (easeOutBack).
  late Animation<double> _scaleAnim;
  /// Fades the whole splash content from transparent to fully opaque.
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _scaleAnim = Tween<double>(begin: 0.7, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeIn);
    _ctrl.forward();
    _checkAuth();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  /// Waits for the animation, loads tasks, then navigates to the correct page.
  Future<void> _checkAuth() async {
    // Wait for animation to play
    await Future.delayed(const Duration(milliseconds: 1500));

    if (!mounted) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // Already logged in — load tasks then go home
      await Provider.of<AuthProvider>(context, listen: false).loadSavedAvatar();
      await Provider.of<TaskProvider>(context, listen: false).loadTasks();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } else {
      // Not logged in — still load any guest tasks saved locally
      await Provider.of<TaskProvider>(context, listen: false).loadTasks();
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: ScaleTransition(
              scale: _scaleAnim,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // App icon
                  Container(
                    width: 90, height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white, size: 48),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'StudyList',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Stay productive, stay ahead',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 48),
                  // Loading indicator shown while tasks and auth state load
                  const SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
