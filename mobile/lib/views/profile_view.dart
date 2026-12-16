import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';

/// Profile tab: account, preferences (reminder, dark mode, helpline), privacy & data, logout.
class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  /// Bottom sheet: camera or gallery → upload the photo to the backend (Cloudinary).
  Future<void> changePhoto(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    // Smaller image = faster upload and always under the 5 MB limit.
    final photo = await ImagePicker().pickImage(source: source, maxWidth: 1024, imageQuality: 85);
    if (photo == null || !context.mounted) return;

    final auth = context.read<AuthViewModel>();
    final ok = await auth.uploadProfilePic(photo.path);
    if (!context.mounted) return;
    showMessage(context, ok ? 'Profile photo updated' : auth.error!);
  }

  Future<void> deleteAccount(BuildContext context) async {
    final yes = await showConfirmDialog(
      context,
      title: 'Delete account?',
      message: 'This permanently deletes your account and all your check-ins. This cannot be undone.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!yes || !context.mounted) return;

    final auth = context.read<AuthViewModel>();
    final ok = await auth.deleteAccount();
    if (!context.mounted) return;
    if (ok) {
      context.read<AssessmentViewModel>().clear();
      Navigator.pushNamedAndRemoveUntil(context, Routes.login, (route) => false);
    } else {
      showMessage(context, auth.error!);
    }
  }

  /// Shares a CSV file of all check-ins (date, score, band).
  Future<void> exportData(BuildContext context) async {
    final user = context.read<AuthViewModel>().user!;
    final history = context.read<AssessmentViewModel>().history;
    final lines = [
      'date,score,band',
      for (final item in history) '${item.createdAt.toIso8601String()},${item.score},${item.band}',
    ];
    final file = XFile.fromData(utf8.encode(lines.join('\n')), mimeType: 'text/csv');
    await SharePlus.instance.share(ShareParams(
      text: 'CampusMind data for ${user.name} (${user.email})',
      files: [file],
      fileNameOverrides: ['campusmind_checkins.csv'],
    ));
  }

  Future<void> toggleReminder(BuildContext context, bool on) async {
    final ok = await context.read<SettingsViewModel>().setWeeklyReminder(on);
    if (!ok && context.mounted) {
      showMessage(context, 'Allow notifications for CampusMind in your phone settings first');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final checkIns = context.watch<AssessmentViewModel>().history.length;
    final user = auth.user;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final isDark = theme.brightness == Brightness.dark;

    if (user == null) {
      return ErrorView(message: "Couldn't load your profile.", onRetry: auth.refreshUser);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        // Header: photo, name, email, member since, edit button
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                UserAvatar(user: user, radius: 32),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: theme.textTheme.titleMedium),
                      Text(user.email, style: TextStyle(color: muted)),
                      const SizedBox(height: 2),
                      Text(
                        'Member since ${DateFormat('MMM y').format(user.createdAt)} · $checkIns check-ins',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Change photo',
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: auth.isLoading ? null : () => changePhoto(context),
                ),
              ],
            ),
          ),
        ),
        if (auth.isLoading) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
        ],

        const SectionLabel('Preferences'),
        Card(
          child: Column(
            children: [
              CheckboxListTile(
                title: const Text('Weekly check-in reminder'),
                value: settings.weeklyReminder,
                onChanged: (on) => toggleReminder(context, on!),
              ),
              CheckboxListTile(
                title: const Text('Dark mode'),
                value: isDark,
                onChanged: (on) => settings.setThemeMode(on! ? ThemeMode.dark : ThemeMode.light),
              ),
              ListTile(
                leading: const IconBox(Icons.phone_outlined, size: 40),
                title: const Text(helplineName, style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('$helplineNumber · $helplineHours'),
                trailing: const Icon(Icons.chevron_right),
                onTap: callHelpline,
              ),
            ],
          ),
        ),

        const SectionLabel('Privacy & data'),
        Card(
          child: Column(
            children: [
              MenuTile('Export my data', onTap: () => exportData(context)),
              MenuTile('Privacy policy', onTap: () => showPrivacySheet(context)),
              MenuTile(
                'Delete account and all data',
                color: theme.colorScheme.error,
                onTap: auth.isLoading ? null : () => deleteAccount(context),
              ),
            ],
          ),
        ),

        const SectionLabel('App'),
        Card(
          child: Column(
            children: [
              MenuTile(
                'Settings',
                icon: Icons.settings_outlined,
                onTap: () => Navigator.pushNamed(context, Routes.settings),
              ),
              MenuTile(
                'About & help',
                icon: Icons.help_outline,
                onTap: () => Navigator.pushNamed(context, Routes.about),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () => confirmLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Log out'),
        ),
        const SizedBox(height: 16),
        Text(
          'CampusMind v$appVersion · Model v$modelVersion',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}
