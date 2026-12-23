import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';

const habitIcons = {
  'sleep_hours': Icons.bedtime_outlined,
  'social_hours': Icons.smartphone_outlined,
  'unlocks': Icons.lock_open_outlined,
  'study_hours': Icons.menu_book_outlined,
  'activity_hours': Icons.directions_run,
};

class HabitsCard extends StatelessWidget {
  const HabitsCard(this.log, {super.key});
  final DailyLog log;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final met = habits.where((habit) => habit.isMet(log, user)).length;

    Widget tile(IconData icon, String label, String value, bool? isMet) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              children: [
                Text(value, style: theme.textTheme.titleMedium),
                if (isMet != null) ...[
                  const SizedBox(width: 4),
                  Icon(isMet ? Icons.check_circle : Icons.cancel_outlined,
                      size: 16, color: isMet ? AppColors.good : AppColors.atRisk),
                ],
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          ),
        ],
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
                Expanded(child: Text('Habits', style: theme.textTheme.titleMedium)),
                Text('$met of ${habits.length} goals met', style: TextStyle(color: muted)),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.1,
              children: [
                for (final habit in habits)
                  tile(habitIcons[habit.key]!, habit.label, habit.show(habit.valueOf(log)), habit.isMet(log, user)),
                tile(Icons.mood_outlined, 'Stress', log.stressLevel, null),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => Navigator.pushNamed(context, Routes.goals),
                child: const Text('Change goals'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
