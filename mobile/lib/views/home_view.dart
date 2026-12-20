import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/habits_card.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key, required this.onSelectTab});
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final vm = context.watch<DailyViewModel>();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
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

          if (!vm.loaded)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()))
          else if (vm.error != null && vm.logs.isEmpty)
            ErrorView(message: vm.error!, onRetry: vm.load)
          else if (vm.logs.isEmpty)
            const WelcomeCard()
          else
            const LatestDayCard(),
          const SizedBox(height: 16),

          if (!vm.usageAccess) ...[
            const UsageAccessCard(),
            const SizedBox(height: 16),
          ],
          if (vm.loaded && !vm.checkedToday) ...[
            const StartCheckInCard(),
            const SizedBox(height: 16),
          ],
          if (vm.latest != null) HabitsCard(vm.latest!),

          if (vm.logs.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: StatTile(label: 'Days tracked', value: '${vm.logs.length}', onTap: () => onSelectTab(1)),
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

class LatestDayCard extends StatelessWidget {
  const LatestDayCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyViewModel>();
    final latest = vm.latest!;
    final change = vm.changeFromLast;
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
                    child: Text(
                      vm.checkedToday ? 'Today' : 'Last day · ${timeAgo(latest.date)}',
                      style: TextStyle(color: muted),
                    ),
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
                      '${up ? '+' : ''}${change.toStringAsFixed(1)} vs last day',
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
            ],
          ),
        ),
      ),
    );
  }
}

class StartCheckInCard extends StatelessWidget {
  const StartCheckInCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final time = context.watch<SettingsViewModel>().dailyTime;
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
                      "Do today's check now",
                      style: TextStyle(color: colors.onPrimary, fontSize: 17, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time == null ? '4 quick questions' : 'Or answer the notification at ${time.format(context)}',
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

class UsageAccessCard extends StatelessWidget {
  const UsageAccessCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const IconBox(Icons.smartphone_outlined),
        title: const Text('Phone data is off'),
        subtitle: const Text('Turn on usage access, so you never have to type your screen time.'),
        trailing: const Icon(Icons.chevron_right),
        onTap: context.read<DailyViewModel>().askUsageAccess,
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
              'Your phone measures your social media time and unlocks. You answer four quick questions a day '
              'and get a wellbeing score from 1 to 10.',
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
