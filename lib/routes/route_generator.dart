import 'package:flutter/material.dart';

import '../pages/auth/login_page.dart';
import '../pages/splash_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/home_page.dart';
import '../pages/add_task_page.dart';
import '../pages/settings_page.dart';
import '../pages/profile_page.dart';
import '../pages/account_page.dart';
import '../pages/about_page.dart';

import 'app_routes.dart';

/// Generates [MaterialPageRoute]s for every named route in the app.
///
/// Plugged into [MaterialApp.onGenerateRoute] so all navigation goes through
/// one place. Unknown routes fall back to [SplashPage] rather than crashing,
/// which also re-runs the auth check as a safe default.
class RouteGenerator {
  static Route generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());

      case AppRoutes.login:
        return MaterialPageRoute(builder: (_) => const LoginPage());

      case AppRoutes.register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());

      case AppRoutes.home:
        return MaterialPageRoute(builder: (_) => const HomePage());

      case AppRoutes.addTask:
        return MaterialPageRoute(builder: (_) => const AddTaskPage());

      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsPage());

      case AppRoutes.profile:
        return MaterialPageRoute(builder: (_) => const ProfilePage());

      case AppRoutes.account:
        return MaterialPageRoute(builder: (_) => const AccountPage());

      case AppRoutes.about:
        return MaterialPageRoute(builder: (_) => const AboutPage());

      // Unknown route — fall back to splash so auth state is re-evaluated
      default:
        return MaterialPageRoute(builder: (_) => const SplashPage());
    }
  }
}
