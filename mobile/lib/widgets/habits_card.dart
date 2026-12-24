import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'common_widgets.dart';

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
    final met = habits.where((habit) => habit.isMet(log, user)).length;

    return TitledCard(
      title: 'Habits',
      trailing: MutedText('$met of ${habits.length} goals met'),
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.1,
            children: [
              for (final habit in habits)
                HabitTile(
                  icon: habitIcons[habit.key]!,
                  label: habit.label,
                  value: habit.show(habit.valueOf(log)),
                  met: habit.isMet(log, user),
                ),
              HabitTile(icon: Icons.mood_outlined, label: 'Stress', value: log.stressLevel),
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
    );
  }
}

class HabitTile extends StatelessWidget {
  const HabitTile({super.key, required this.icon, required this.label, required this.value, this.met});
  final IconData icon;
  final String label;
  final String value;
  final bool? met;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              if (met != null) ...[
                const SizedBox(width: 4),
                Icon(
                  met! ? Icons.check_circle : Icons.cancel_outlined,
                  size: 16,
                  color: met! ? AppColors.good : AppColors.atRisk,
                ),
              ],
            ],
          ),
        ),
        FittedBox(fit: BoxFit.scaleDown, child: MutedText(label, small: true)),
      ],
    );
  }
}
