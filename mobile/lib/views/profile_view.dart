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
    final source = await showPhotoSourceSheet(context);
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
    final csv = context.read<DailyViewModel>().toCsv();
    final file = XFile.fromData(utf8.encode(csv), mimeType: 'text/csv');
    await SharePlus.instance.share(
      ShareParams(
        text: 'CampusMind data for ${user.name} (${user.email})',
        files: [file],
        fileNameOverrides: ['campusmind_days.csv'],
      ),
    );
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
    final user = auth.user;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (user == null) {
      return ErrorView(message: "Couldn't load your profile.", onRetry: auth.refreshUser);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        ProfileHeader(onEditPhoto: auth.isLoading ? null : () => changePhoto(context)),
        if (auth.isLoading) ...[const SizedBox(height: 8), const LinearProgressIndicator()],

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
        const MutedText('CampusMind v$appVersion · Model v$modelVersion', small: true, center: true),
      ],
    );
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.onEditPhoto});
  final VoidCallback? onEditPhoto;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user!;
    final days = context.watch<DailyViewModel>().logs.length;
    return Card(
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
                  Text(user.name, style: Theme.of(context).textTheme.titleMedium),
                  MutedText(user.email),
                  const SizedBox(height: 2),
                  MutedText(
                    'Member since ${DateFormat('MMM y').format(user.createdAt)} · $days days tracked',
                    small: true,
                  ),
                ],
              ),
            ),
            IconButton.outlined(
              tooltip: 'Change photo',
              icon: const Icon(Icons.edit_outlined, size: 20),
              onPressed: onEditPhoto,
            ),
          ],
        ),
      ),
    );
  }
}
