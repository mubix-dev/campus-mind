import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import 'common_widgets.dart';

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  bool danger = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: danger ? TextButton.styleFrom(foregroundColor: AppColors.atRisk) : null,
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

Future<void> confirmLogout(BuildContext context) async {
  final yes = await showConfirmDialog(
    context,
    title: 'Log out?',
    message: "You'll need to log in again to see your days. The daily question stops until then.",
    confirmText: 'Log out',
  );
  if (!yes || !context.mounted) return;

  await context.read<AuthViewModel>().logout();
  if (!context.mounted) return;
  await leaveAccount(context);
}

Future<void> leaveAccount(BuildContext context) async {
  context.read<DailyViewModel>().clear();
  await context.read<SettingsViewModel>().clearDaily();
  if (!context.mounted) return;
  Navigator.pushNamedAndRemoveUntil(context, Routes.login, (route) => false);
}

void showInfoSheet(BuildContext context, String title, List<Widget> children) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            ...children,
          ],
        ),
      ),
    ),
  );
}

void showBandInfoSheet(BuildContext context) {
  showInfoSheet(context, 'What does my score mean?', [
    const SizedBox(height: 8),
    const MutedText(
      'A machine-learning model trained on student survey data looks at your social media hours, '
      'phone unlocks, study, physical activity, sleep and stress. '
      'It predicts a wellbeing score from 1 to 10, which falls in one of three bands:',
    ),
    const SizedBox(height: 16),
    for (final band in ['good', 'moderate', 'at_risk']) ...[
      BandChip(band),
      const SizedBox(height: 6),
      Text(bandDescription(band)),
      const SizedBox(height: 16),
    ],
    const MutedText('CampusMind is a self-check tool, not a medical diagnosis.', small: true),
  ]);
}

void showPrivacySheet(BuildContext context) {
  const points = {
    'What we store':
        'Your name, email, password (stored hashed, so nobody can read it), optional profile photo, '
        'your age, gender and country, your daily answers and scores, and two totals from your phone: '
        'hours on social media and number of unlocks.',
    'Why': 'Only to show your score, your history and your daily mission. Nothing is sold or shared for ads.',
    'Your AI coach':
        'To write your mission, today\'s habit numbers and your scores from the last 7 days are sent to '
        'Google Gemini. Your name, email, age, gender and country are not sent. '
        'If the AI is not available, a ready-made mission is shown instead.',
    'Emails':
        'Your sign-up code, the welcome email and password reset codes are sent through Brevo, '
        'an email service. It receives only your name and email.',
    'What the admin sees':
        'Only totals and averages, like how many people checked in today. '
        'Health numbers stay hidden until 5 or more people have data, and the same rule applies to each '
        'age group, gender and country. The admin never sees your name, email or your days.',
    'What we never read':
        'Your messages, your photos, or what you do inside other apps. '
        'The time for each app stays on your phone. Only the total is sent.',
    'Your control': 'Export your data or delete your account and all your data any time from Profile.',
  };

  showInfoSheet(context, 'Privacy policy', [
    const SizedBox(height: 16),
    for (final point in points.entries) ...[
      Text(point.key, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text(point.value),
      const SizedBox(height: 14),
    ],
  ]);
}

Future<ImageSource?> showPhotoSourceSheet(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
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
}
