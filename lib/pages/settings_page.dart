import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/settings_provider.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../core/constants/app_colors.dart';
import '../services/notification_service.dart';
import '../widgets/common/user_avatar.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.account),
              child: Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    UserAvatar(
                      avatarPath: auth.avatarPath,
                      size: 56,
                      radius: 18,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.name.isNotEmpty ? auth.name : 'Student',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            auth.email.isNotEmpty ? auth.email : 'No email set',
                            style: const TextStyle(
                              fontFamily: 'Nunito',
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textDisabled,
                    ),
                  ],
                ),
              ),
            ),
            _SettingGroup(
              label: 'Appearance',
              children: [
                _SettingTile(
                  icon: Icons.dark_mode_rounded,
                  iconColor: const Color(0xFF7B95FF),
                  title: 'Dark Mode',
                  trailing: Switch.adaptive(
                    value: settings.isDark,
                    activeColor: AppColors.primary,
                    onChanged: (_) => settings.toggleTheme(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _SettingGroup(
              label: 'Notifications',
              children: [
                _SettingTile(
                  icon: Icons.notifications_rounded,
                  iconColor: AppColors.accentAmber,
                  title: 'Push Notifications',
                  trailing: Switch.adaptive(
                    value: settings.notificationsEnabled,
                    activeColor: AppColors.primary,
                    onChanged: (_) => settings.toggleNotifications(),
                  ),
                ),
                if (settings.notificationsEnabled)
                  _SettingTile(
                    icon: Icons.notifications_active_rounded,
                    iconColor: AppColors.accentGreen,
                    title: 'Send Test Notification',
                    onTap: () async {
                      await NotificationService.showNow(
                        title: '📚 Test Notification',
                        body: 'Notifications are working correctly!',
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Test notification sent!'),
                          backgroundColor: AppColors.accentGreen,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _SettingGroup(
              label: 'Account',
              children: [
                _SettingTile(
                  icon: Icons.manage_accounts_rounded,
                  iconColor: AppColors.primary,
                  title: 'My Account',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.account),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingGroup extends StatelessWidget {
  final String label;
  final List<Widget> children;
  const _SettingGroup({required this.label, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label.toUpperCase(),
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
      trailing:
          trailing ??
          (onTap != null
              ? const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textDisabled,
                )
              : null),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
