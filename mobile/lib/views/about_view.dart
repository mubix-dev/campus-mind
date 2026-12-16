import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';

/// About & help: what the app does, how the score works, privacy.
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
          Text('Version 1.0.0', textAlign: TextAlign.center, style: TextStyle(color: muted)),
          const SizedBox(height: 20),
          const InfoCard(
            icon: Icons.psychology_outlined,
            title: 'What is CampusMind?',
            text: 'A quick weekly check-in for students. You answer 12 questions about your phone use, '
                'sleep, study and stress, and get a wellbeing score with personal tips.',
          ),
          const InfoCard(
            icon: Icons.insights_outlined,
            title: 'How your score works',
            text: 'A machine-learning model trained on student survey data predicts a score from 1 to 10 '
                'from your social media hours, phone unlocks, study, physical activity, sleep and stress. '
                'Your other answers do not change the score. '
                'An AI assistant then explains the main factors and suggests small changes.',
          ),
          const InfoCard(
            icon: Icons.lock_outline,
            title: 'Your privacy',
            text: 'Your check-ins are linked only to your account. You can delete your account and all '
                'your data at any time from the Profile tab.',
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

/// A card with an icon, a title and a paragraph.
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
