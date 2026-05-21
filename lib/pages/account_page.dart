import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../routes/app_routes.dart';
import '../core/constants/app_colors.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  late TextEditingController nameController;
  late TextEditingController emailController;
  final _picker = ImagePicker();
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    nameController = TextEditingController(text: auth.name);
    emailController = TextEditingController(text: auth.email);
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source, imageQuality: 85, maxWidth: 512);
    if (picked != null && mounted) {
      Provider.of<AuthProvider>(context, listen: false).updateProfile(avatarPath: picked.path);
    }
  }

  void _showPickerSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        final auth = Provider.of<AuthProvider>(context, listen: false);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(4)),
                ),
                const SizedBox(height: 20),
                const Text('Change Photo', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 18)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: _PickerOption(
                        icon: Icons.camera_alt_rounded,
                        label: 'Camera',
                        color: AppColors.primary,
                        onTap: () { Navigator.pop(context); _pickImage(ImageSource.camera); },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _PickerOption(
                        icon: Icons.photo_library_rounded,
                        label: 'Gallery',
                        color: AppColors.accentPurple,
                        onTap: () { Navigator.pop(context); _pickImage(ImageSource.gallery); },
                      ),
                    ),
                  ],
                ),
                if (auth.avatarPath.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      auth.updateProfile(avatarPath: '');
                    },
                    icon: const Icon(Icons.delete_outline_rounded, color: AppColors.accent),
                    label: const Text('Remove photo', style: TextStyle(color: AppColors.accent, fontFamily: 'Nunito', fontWeight: FontWeight.w600)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _saveChanges() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    auth.updateProfile(name: nameController.text.trim(), email: emailController.text.trim());
    setState(() => _editing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Profile updated!'),
        backgroundColor: AppColors.accentGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Logout', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800)),
        content: const Text('Are you sure you want to sign out?', style: TextStyle(fontFamily: 'Nunito')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(fontFamily: 'Nunito', color: AppColors.textSecondary)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.accent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () async{
              await Provider.of<AuthProvider>(context, listen: false).logout();
              Provider.of<TaskProvider>(context, listen: false).clearTasks();
              if (!context.mounted) return;
              Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
            },
            child: const Text('Logout', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final tasks = Provider.of<TaskProvider>(context);
    final total = tasks.tasks.length;
    final done = tasks.tasks.where((t) => t.isDone).length;
    final pending = total - done;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        actions: [
          if (!_editing)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit profile',
              onPressed: () => setState(() => _editing = true),
            )
          else
            TextButton(
              onPressed: _saveChanges,
              child: const Text('Save', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, color: AppColors.primary, fontSize: 15)),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _showPickerSheet,
                    child: Stack(
                      children: [
                        Container(
                          width: 110, height: 110,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: auth.avatarPath.isEmpty
                                ? const LinearGradient(colors: [AppColors.primaryDark, AppColors.primaryLight])
                                : null,
                            boxShadow: [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 20, offset: const Offset(0, 6))],
                          ),
                          child: ClipOval(
                            child: auth.avatarPath.isNotEmpty
                                ? Image.file(File(auth.avatarPath), fit: BoxFit.cover)
                                : const Icon(Icons.person_rounded, color: Colors.white, size: 56),
                          ),
                        ),
                        Positioned(
                          bottom: 2, right: 2,
                          child: Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                            ),
                            child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    auth.name.isNotEmpty ? auth.name : 'Student',
                    style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(auth.email, style: const TextStyle(fontFamily: 'Nunito', fontSize: 14, color: AppColors.textSecondary)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Student Productivity User',
                      style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            Row(
              children: [
                _StatCard(label: 'Total Tasks', value: '$total', color: AppColors.primary),
                const SizedBox(width: 12),
                _StatCard(label: 'Completed', value: '$done', color: AppColors.accentGreen),
                const SizedBox(width: 12),
                _StatCard(label: 'Pending', value: '$pending', color: AppColors.accentAmber),
              ],
            ),
            const SizedBox(height: 28),

            _sectionLabel('Profile Information'),
            const SizedBox(height: 12),
            _InfoCard(
              children: [
                _InfoField(
                  icon: Icons.person_outline_rounded,
                  label: 'Full Name',
                  controller: nameController,
                  editing: _editing,
                ),
                const _Divider(),
                _InfoField(
                  icon: Icons.email_outlined,
                  label: 'Email Address',
                  controller: emailController,
                  editing: _editing,
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
            const SizedBox(height: 28),

            _sectionLabel('Account Actions'),
            const SizedBox(height: 12),
            _InfoCard(
              children: [
                ListTile(
                  leading: Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.logout_rounded, color: AppColors.accent, size: 20),
                  ),
                  title: const Text('Logout', style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 15, color: AppColors.accent)),
                  trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textDisabled),
                  onTap: _confirmLogout,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              ],
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Text(
    text,
    style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.textSecondary, letterSpacing: 0.5),
  );
}


class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(children: children),
    );
  }
}

class _InfoField extends StatelessWidget {
  final IconData icon;
  final String label;
  final TextEditingController controller;
  final bool editing;
  final TextInputType keyboardType;

  const _InfoField({
    required this.icon,
    required this.label,
    required this.controller,
    required this.editing,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: editing
                ? TextField(
                    controller: controller,
                    keyboardType: keyboardType,
                    style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 15),
                    decoration: InputDecoration(
                      labelText: label,
                      labelStyle: const TextStyle(fontFamily: 'Nunito', fontSize: 12, color: AppColors.textSecondary),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: AppColors.textSecondary)),
                      const SizedBox(height: 2),
                      Text(
                        controller.text.isNotEmpty ? controller.text : '—',
                        style: const TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Divider(height: 1, color: AppColors.border),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w800, fontSize: 24, color: color)),
            const SizedBox(height: 4),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Nunito', fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PickerOption({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontFamily: 'Nunito', fontWeight: FontWeight.w700, fontSize: 14, color: color)),
          ],
        ),
      ),
    );
  }
}
