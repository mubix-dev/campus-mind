import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/details_sheet.dart';
import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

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
      message: 'This permanently deletes your account and all your days. This cannot be undone.',
      confirmText: 'Delete',
      danger: true,
    );
    if (!yes || !context.mounted) return;

    final auth = context.read<AuthViewModel>();
    final ok = await auth.deleteAccount();
    if (!context.mounted) return;
    if (ok) {
      await leaveAccount(context);
    } else {
      showMessage(context, auth.error!);
    }
  }

  Future<void> exportData(BuildContext context) async {
    final user = context.read<AuthViewModel>().user!;
    final logs = context.read<DailyViewModel>().logs;
    final lines = [
      'date,score,band,stress,sleep,study,activity,social_media,unlocks,estimated',
      for (final log in logs)
        '${DateFormat('yyyy-MM-dd').format(log.date)},${log.score},${log.band},${log.stressLevel},${log.sleepHours},'
            '${log.studyHours},${log.activityHours},${log.socialHours},${log.unlocks},${log.estimated}',
    ];
    final file = XFile.fromData(utf8.encode(lines.join('\n')), mimeType: 'text/csv');
    await SharePlus.instance.share(ShareParams(
      text: 'CampusMind data for ${user.name} (${user.email})',
      files: [file],
      fileNameOverrides: ['campusmind_days.csv'],
    ));
  }

  Future<void> changeTime(BuildContext context) async {
    final settings = context.read<SettingsViewModel>();
    final time = await showTimePicker(context: context, initialTime: settings.dailyTime ?? TimeOfDay.now());
    if (time == null) return;
    final allowed = await settings.setDailyTime(time);
    if (!allowed && context.mounted) {
      showMessage(context, 'Allow notifications for CampusMind in your phone settings first');
    }
  }

  void editDetails(BuildContext context) {
    showModalBottomSheet(context: context, isScrollControlled: true, builder: (context) => const DetailsSheet());
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final days = context.watch<DailyViewModel>().logs.length;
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
                        'Member since ${DateFormat('MMM y').format(user.createdAt)} · $days days tracked',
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
              ListTile(
                title: const Text('Daily check time'),
                trailing: Text(
                  settings.dailyTime?.format(context) ?? 'Off',
                  style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary),
                ),
                onTap: () => changeTime(context),
              ),
              MenuTile('Personal details', onTap: () => editDetails(context)),
              MenuTile('My goals', onTap: () => Navigator.pushNamed(context, Routes.goals)),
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
