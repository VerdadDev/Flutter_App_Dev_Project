/// Defines all named route constants for the application.
///
/// Centralising route strings here prevents typos and makes refactoring route
/// names a single-file change. All [Navigator.pushNamed] calls and
/// [RouteGenerator] should reference these constants instead of raw strings.
class AppRoutes {
  static const splash    = '/';           // Initial route — checks auth state
  static const login     = '/login';
  static const register  = '/register';
  static const home      = '/home';       // Main task list / dashboard
  static const addTask   = '/add-task';
  static const settings  = '/settings';
  static const profile   = '/profile';
  static const account   = '/account';   // Account management (edit profile, logout)
  static const about     = '/about';
}
