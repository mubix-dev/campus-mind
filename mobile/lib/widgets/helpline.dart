// National Youth Helpline (HEC × UNFPA × Prime Minister's Youth Programme):
// the details, the "call" action and the two support cards.
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import 'common_widgets.dart';

const helplineName = 'National Youth Helpline';
const helplineNumber = '0800-69457';
const helplineHours = 'Mon–Fri 8 AM – 10 PM';

/// Opens the phone dialer with the number filled in (the user presses call).
Future<void> callHelpline() => launchUrl(Uri(scheme: 'tel', path: '080069457'));

/// Mon–Fri, 8 AM to 10 PM (phone's local time).
bool helplineOpenNow() {
  final now = DateTime.now();
  final weekday = now.weekday <= DateTime.friday;
  return weekday && now.hour >= 8 && now.hour < 22;
}

/// Big card with "Open now" and a "Call 0800-69457" button.
class HelplineCard extends StatelessWidget {
  const HelplineCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final open = helplineOpenNow();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.primary, width: 1.2),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBox(Icons.phone_outlined, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(helplineName, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text('Free · confidential · $helplineHours',
                        style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: (open ? AppColors.good : colors.onSurfaceVariant).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  open ? 'Open now' : 'Closed now',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: open ? AppColors.good : colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: callHelpline, child: const Text('Call $helplineNumber')),
          ),
          const SizedBox(height: 10),
          Text(
            "An HEC × UNFPA × Prime Minister's Youth Programme initiative",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// "You don't have to handle this alone" card, for at-risk results.
class HelpCard extends StatelessWidget {
  const HelpCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.atRisk.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.atRisk.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.favorite_outline, color: AppColors.atRisk),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("You don't have to handle this alone", style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Reach out to your campus counselling service or someone you trust this week. '
                  'If you ever feel unsafe, call your local emergency number right away.',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
