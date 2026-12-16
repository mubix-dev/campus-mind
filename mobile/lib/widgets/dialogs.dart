// Everything that pops up: messages, yes/no dialogs and the information sheets.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'common_widgets.dart';

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

/// Yes / no dialog. Returns true if the user confirmed.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmText,
  bool danger = false, // true = red button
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
  return confirmed ?? false; // null = the user tapped outside the dialog
}

/// Asks "Log out?", then logs out and opens the Login screen. Used by the drawer and Profile.
Future<void> confirmLogout(BuildContext context) async {
  final yes = await showConfirmDialog(
    context,
    title: 'Log out?',
    message: "You'll need to log in again to see your check-ins.",
    confirmText: 'Log out',
  );
  if (!yes || !context.mounted) return;

  await context.read<AuthViewModel>().logout();
  if (!context.mounted) return;
  context.read<AssessmentViewModel>().clear();
  Navigator.pushNamedAndRemoveUntil(context, Routes.login, (route) => false);
}

/// Bottom sheet with a title and some content. The two sheets below use it.
void showInfoSheet(BuildContext context, String title, List<Widget> children) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true, // lets the sheet grow as tall as its content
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

/// Bottom sheet: "What does my score mean?"
void showBandInfoSheet(BuildContext context) {
  final theme = Theme.of(context);
  final muted = theme.colorScheme.onSurfaceVariant;

  showInfoSheet(context, 'What does my score mean?', [
    const SizedBox(height: 8),
    Text(
      'A machine-learning model trained on student survey data looks at your social media hours, '
      'phone unlocks, study, physical activity, sleep and stress. '
      'It predicts a wellbeing score from 1 to 10, which falls in one of three bands:',
      style: theme.textTheme.bodyMedium?.copyWith(color: muted),
    ),
    const SizedBox(height: 16),
    for (final band in ['good', 'moderate', 'at_risk']) ...[
      BandChip(band),
      const SizedBox(height: 6),
      Text(bandDescription(band)),
      const SizedBox(height: 16),
    ],
    Text(
      'CampusMind is a self-check tool, not a medical diagnosis.',
      style: theme.textTheme.bodySmall?.copyWith(color: muted),
    ),
  ]);
}

/// Bottom sheet: privacy policy in plain words.
void showPrivacySheet(BuildContext context) {
  const points = {
    'What we store': 'Your name, email, password (stored hashed, so nobody can read it), optional profile photo, '
        'your check-in answers, scores and AI insights.',
    'Why': 'Only to show your score, your history and your personal tips. Nothing is sold or shared for ads.',
    'AI insights': 'Your answers (never your name or email) are sent to an AI model to write your insight.',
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
