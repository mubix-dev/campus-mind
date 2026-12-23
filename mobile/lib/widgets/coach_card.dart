import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../theme.dart';
import '../viewmodels/daily_viewmodel.dart';

class CoachCard extends StatefulWidget {
  const CoachCard(this.log, {super.key});
  final DailyLog log;

  @override
  State<CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends State<CoachCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<DailyViewModel>().loadCoach(widget.log));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyViewModel>();
    final log = vm.logs.firstWhere((item) => item.id == widget.log.id, orElse: () => widget.log);
    final coach = log.coach;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    Widget body;
    if (coach != null) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(coach.mission, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(coach.message, style: TextStyle(color: muted)),
          if (coach.previousDone != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  coach.previousDone! ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 18,
                  color: coach.previousDone! ? AppColors.good : muted,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(coach.previousDone! ? "Yesterday's mission: done" : "Yesterday's mission: not done yet"),
                ),
              ],
            ),
          ],
        ],
      );
    } else if (vm.coachLoading.contains(log.id)) {
      body = Row(
        children: [
          const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          const SizedBox(width: 12),
          Expanded(child: Text('Your coach is choosing a mission…', style: TextStyle(color: muted))),
        ],
      );
    } else {
      body = TextButton.icon(
        onPressed: () => vm.loadCoach(log),
        icon: const Icon(Icons.refresh),
        label: const Text('Get my mission'),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text('Your mission', style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.primary)),
              ],
            ),
            const SizedBox(height: 12),
            body,
          ],
        ),
      ),
    );
  }
}
