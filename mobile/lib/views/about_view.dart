import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models.dart';

import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Scaffold(
      appBar: AppBar(title: const Text('About & help')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const SizedBox(height: 8),
          Center(child: SvgPicture.asset('assets/images/campusmind_mark.svg', width: 72)),
          const SizedBox(height: 12),
          Text('CampusMind', textAlign: TextAlign.center, style: theme.textTheme.headlineSmall),
          Text('Version $appVersion · Model $modelVersion', textAlign: TextAlign.center, style: TextStyle(color: muted)),
          const SizedBox(height: 20),
          const InfoCard(
            icon: Icons.psychology_outlined,
            title: 'What is CampusMind?',
            text: 'A daily habit coach for students. Your phone measures your social media time and unlocks, '
                'you answer four quick questions, and your score arrives as a notification.',
          ),
          const InfoCard(
            icon: Icons.flag_outlined,
            title: 'Your daily mission',
            text: 'Each day the app checks which of your missed goals would raise your score the most, '
                'and makes that your mission. The AI coach writes it in friendly words. '
                'The next day, your data shows if you did it.',
          ),
          const InfoCard(
            icon: Icons.insights_outlined,
            title: 'How your score works',
            text: 'A machine-learning model trained on student survey data predicts a score from 1 to 10 '
                'from your social media hours, phone unlocks, study, physical activity, sleep and stress. '
                'Your age, gender and country do not change the score.',
          ),
          const InfoCard(
            icon: Icons.lock_outline,
            title: 'Your privacy',
            text: 'Your days are linked only to your account. The admin only sees totals for groups of 5 or more '
                'people. You can delete your account and all your data at any time from the Profile tab.',
          ),
          TextButton.icon(
            onPressed: () => showPrivacySheet(context),
            icon: const Icon(Icons.lock_outline),
            label: const Text('Read the privacy policy'),
          ),
          TextButton.icon(
            onPressed: () => showBandInfoSheet(context),
            icon: const Icon(Icons.info_outline),
            label: const Text('What does my score mean?'),
          ),
          const SizedBox(height: 8),
          const HelpCard(),
          const SizedBox(height: 16),
          Text(
            'CampusMind is a self-check tool, not a medical diagnosis.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.icon, required this.title, required this.text});
  final IconData icon;
  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(text, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
