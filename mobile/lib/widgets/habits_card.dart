import 'package:flutter/material.dart';

import '../models.dart';

class HabitsCard extends StatelessWidget {
  const HabitsCard(this.log, {super.key});
  final DailyLog log;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget tile(IconData icon, String label, String value) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleMedium),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      );
    }

    final tiles = [
      tile(Icons.bedtime_outlined, 'Sleep', '${log.sleepHours} h'),
      tile(Icons.smartphone_outlined, 'Social media', '${log.socialHours} h'),
      tile(Icons.lock_open_outlined, 'Unlocks', '${log.unlocks}'),
      tile(Icons.menu_book_outlined, 'Study', '${log.studyHours} h'),
      tile(Icons.directions_run, 'Activity', '${log.activityHours} h'),
      tile(Icons.mood_outlined, 'Stress', log.stressLevel),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Habits', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.1,
              children: tiles,
            ),
          ],
        ),
      ),
    );
  }
}
