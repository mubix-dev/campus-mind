import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';

/// Home tab: greeting, last check-in, "Start a new check-in", recommendations.
class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.onSelectTab});
  final ValueChanged<int> onSelectTab; // 1 = History, 2 = Profile

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final vm = context.watch<AssessmentViewModel>();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final recommendations = vm.latestDetail?.insight?.recommendations ?? [];

    return RefreshIndicator(
      onRefresh: vm.loadHistory,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // "Wednesday, 15 Oct" / "Hi, Ayesha" + avatar
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(DateFormat('EEEE, d MMM').format(DateTime.now()), style: TextStyle(color: muted)),
                    const SizedBox(height: 2),
                    Text('Hi, ${user?.firstName ?? 'there'}', style: theme.textTheme.headlineSmall),
                  ],
                ),
              ),
              GestureDetector(onTap: () => onSelectTab(2), child: UserAvatar(user: user, radius: 24)),
            ],
          ),
          const SizedBox(height: 20),

          // Last check-in (or loading / error / welcome)
          if (!vm.historyLoaded)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (vm.historyError != null && vm.history.isEmpty)
            ErrorView(message: vm.historyError!, onRetry: vm.loadHistory)
          else if (vm.history.isEmpty)
            const WelcomeCard()
          else
            const LastCheckInCard(),
          const SizedBox(height: 16),

          const StartCheckInCard(),

          if (recommendations.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Your recommendations', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final tip in recommendations) RecommendationTile(tip),
          ],

          if (vm.history.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(label: 'Check-ins', value: '${vm.history.length}', onTap: () => onSelectTab(1)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    label: 'Average score',
                    value: vm.averageScore.toStringAsFixed(1),
                    onTap: () => onSelectTab(1),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () => showBandInfoSheet(context),
              child: const Text('What does my score mean?'),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Last check-in · 3 days ago", big score, "+0.6 vs last", bar and the insight summary.
class LastCheckInCard extends StatelessWidget {
  const LastCheckInCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssessmentViewModel>();
    final latest = vm.latest!; // Home only shows this card when there is a check-in
    final change = vm.changeFromLast; // null for the first check-in
    final summary = vm.latestDetail?.insight?.summary; // null until the AI wrote it
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final color = AppColors.band(latest.band);
    final up = change == null || change >= 0;
    final changeColor = up ? AppColors.good : AppColors.atRisk;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(context, Routes.result, arguments: latest.id),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Last check-in · ${timeAgo(latest.createdAt)}', style: TextStyle(color: muted)),
                  ),
                  BandChip(latest.band),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    latest.score.toStringAsFixed(1),
                    style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, height: 1),
                  ),
                  Text('  / 10', style: theme.textTheme.titleMedium?.copyWith(color: muted)),
                  const Spacer(),
                  if (change != null) ...[
                    Icon(up ? Icons.trending_up : Icons.trending_down, size: 18, color: changeColor),
                    const SizedBox(width: 4),
                    Text(
                      '${up ? '+' : ''}${change.toStringAsFixed(1)} vs last',
                      style: TextStyle(fontWeight: FontWeight.w700, color: changeColor),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              LinearProgressIndicator(
                value: latest.score / 10,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
              ),
              if (summary != null) ...[
                const SizedBox(height: 12),
                Text(summary, maxLines: 3, overflow: TextOverflow.ellipsis),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Big teal "Start a new check-in →" card.
class StartCheckInCard extends StatelessWidget {
  const StartCheckInCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, Routes.checkin),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Start a new check-in',
                      style: TextStyle(color: colors.onPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '12 questions · about 2 minutes',
                      style: TextStyle(color: colors.onPrimary.withValues(alpha: 0.85)),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward, color: colors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tip from the latest AI insight, with a matching icon.
class RecommendationTile extends StatelessWidget {
  const RecommendationTile(this.tip, {super.key});
  final String tip;

  /// Pick an icon from the words in the tip.
  IconData iconFor(String text) {
    final t = text.toLowerCase();
    if (t.contains('sleep') || t.contains('bed')) return Icons.bedtime_outlined;
    if (t.contains('phone') || t.contains('screen') || t.contains('social') || t.contains('app')) {
      return Icons.smartphone_outlined;
    }
    if (t.contains('walk') || t.contains('exercise') || t.contains('activ')) return Icons.directions_walk;
    if (t.contains('study')) return Icons.menu_book_outlined;
    if (t.contains('counsel') || t.contains('helpline') || t.contains('talk')) return Icons.favorite_outline;
    return Icons.lightbulb_outline;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            IconBox(iconFor(tip)),
            const SizedBox(width: 12),
            Expanded(child: Text(tip, style: const TextStyle(fontWeight: FontWeight.w600))),
          ],
        ),
      ),
    );
  }
}

class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.spa_outlined, size: 36, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text('Welcome to CampusMind', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              'Answer 12 quick questions about your sleep, screen time, study and stress. '
              'You get a wellbeing score from 1 to 10 and personal tips.',
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, required this.onTap});
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary)),
              Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}
