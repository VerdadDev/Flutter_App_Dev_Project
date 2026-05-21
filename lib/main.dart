import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/settings_provider.dart';

import 'routes/app_routes.dart';
import 'routes/route_generator.dart';

import 'core/theme/app_theme.dart';
import 'database/sqlite_db.dart';
import 'services/notification_service.dart';

/// Entry point. Initializes Firebase, the local SQLite database, and the
/// notification service before launching the widget tree.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SQLiteDB.init();
  await NotificationService.init();
  runApp(const StudyListApp());
}

/// Root widget of the application.
///
/// Sets up the three global [ChangeNotifierProvider]s and wires cross-provider
/// callbacks so that providers can react to each other without direct coupling:
///  - [TaskProvider] is created first so the other providers can read it.
///  - [SettingsProvider] receives a callback to enable/disable notifications on
///    [TaskProvider] when the user toggles the setting.
///  - [AuthProvider] receives a callback to migrate guest tasks to the new
///    Firebase UID right after a successful registration.
class StudyListApp extends StatelessWidget {
  const StudyListApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [

        ChangeNotifierProvider(create: (_) => TaskProvider()),

        ChangeNotifierProvider(
          create: (ctx) {
            final settings = SettingsProvider();
            final taskProvider = ctx.read<TaskProvider>();
            // Forward notification toggle events from settings to the task layer
            settings.onNotificationsToggled =
                taskProvider.setNotificationsEnabled;
            return settings;
          },
        ),

        ChangeNotifierProvider(
          create: (ctx) {
            final auth = AuthProvider();
            final taskProvider = ctx.read<TaskProvider>();
            // After registration, move any locally-stored guest tasks to the
            // new Firebase account so the user doesn't lose their data.
            auth.onRegisterSuccess = (uid) =>
                taskProvider.migrateGuestTasks(uid);
            return auth;
          },
        ),
      ],
      // Rebuild the MaterialApp whenever the theme setting changes so the
      // ThemeMode switch applies immediately without a full restart.
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'StudyList',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: settings.isDark ? ThemeMode.dark : ThemeMode.light,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: RouteGenerator.generateRoute,
          );
        },
      ),
    );
  }
}
