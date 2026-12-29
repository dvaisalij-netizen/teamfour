import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/safety_constants.dart';
import '../../state/app_controller.dart';
import '../../widgets/local_image.dart';
import '../../widgets/safety_banner.dart';

class ProfileScreen extends StatelessWidget {
  final AppController controller;

  const ProfileScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final s = controller.strings;
    final user = controller.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('profile_title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => _pickAvatar(context),
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.primaryBlue,
                      child: user?.avatarPath != null
                          ? ClipOval(
                              child: SizedBox(
                                width: 68,
                                height: 68,
                                child: buildLocalImageWidget(user!.avatarPath!),
                              ),
                            )
                          : Text(
                              (user?.name ?? 'S').substring(0, 1).toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Safety Manager',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        Text(user?.email ?? ''),
                        const SizedBox(height: 4),
                        Chip(
                          label: Text(
                            user?.role ?? 'Building Safety Manager',
                            style: const TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: s.t('edit_profile'),
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editProfile(context),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(controller.darkMode ? Icons.dark_mode : Icons.light_mode),
                  title: Text(s.t('dark_mode')),
                  value: controller.darkMode,
                  onChanged: controller.toggleDarkMode,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.translate_rounded),
                  title: Text(s.t('language')),
                  subtitle: Text(controller.languageCode == 'ta' ? 'தமிழ் (Tamil)' : 'English'),
                  trailing: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'ta', label: Text('தமிழ்')),
                    ],
                    selected: {controller.languageCode},
                    onSelectionChanged: (set) => controller.setLanguage(set.first),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_off_rounded, color: AppColors.warningAmber),
                  title: Text(s.t('cloud_sync')),
                  subtitle: Text(s.t('cloud_offline')),
                  trailing: TextButton(
                    onPressed: () => _showFirebaseGuide(context),
                    child: const Text('Setup'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SafetyBanner(message: s.t('safety_warning'), compact: true),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout_rounded),
            label: Text(s.t('logout')),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => _confirmDeleteAccount(context),
            icon: const Icon(Icons.delete_forever_rounded, color: AppColors.emergencyRed),
            label: Text(
              s.t('delete_account'),
              style: const TextStyle(color: AppColors.emergencyRed),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAvatar(BuildContext context) async {
    final user = controller.currentUser;
    if (user == null) return;
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file != null) {
        await controller.updateProfile(
          name: user.name,
          email: user.email,
          role: user.role,
          avatarPath: file.path,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not pick photo: $e')),
        );
      }
    }
  }

  Future<void> _editProfile(BuildContext context) async {
    final user = controller.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    final roleCtrl = TextEditingController(text: user.role);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
            const SizedBox(height: 10),
            TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 10),
            TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Role')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              controller.updateProfile(
                name: nameCtrl.text,
                email: emailCtrl.text,
                role: roleCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    roleCtrl.dispose();
  }

  void _showFirebaseGuide(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Firebase Cloud Sync Setup'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: controller.firebaseSync.setupSteps
              .map((line) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(line, style: const TextStyle(fontSize: 13)),
                  ))
              .toList(),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text('This removes your local profile from this device.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.emergencyRed),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.deleteAccount();
    }
  }
}
