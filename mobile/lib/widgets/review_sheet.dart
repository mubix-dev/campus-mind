import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/checkin_viewmodel.dart';
import 'common_widgets.dart';

/// Bottom sheet at the end of the check-in: all 12 answers, "Edit" and "Get my score".
class ReviewSheet extends StatelessWidget {
  const ReviewSheet({super.key, required this.onSubmit});
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CheckInViewModel>();
    final theme = Theme.of(context);
    final answers = {
      'Age': '${vm.age}',
      'Gender': '${vm.gender}',
      'Country': vm.country,
      'Academic level': vm.academicLevel,
      'Most used app': vm.platform,
      'Mainly for': vm.purpose,
      'Social media per day': '${vm.usageHours} h',
      'Phone unlocks per day': '${vm.dailyUnlocks.round()}',
      'Study per day': '${vm.studyHours} h',
      'Physical activity per day': '${vm.activityHours} h',
      'Sleep per night': '${vm.sleepHours} h',
      'Stress level': '${vm.stressLevel}',
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Review your answers', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final answer in answers.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(answer.key, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                    ),
                    Text(answer.value, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            ErrorText(vm.error),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: vm.isLoading ? null : () => Navigator.pop(context),
                    child: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: LoadingButton(label: 'Get my score', loading: vm.isLoading, onPressed: onSubmit),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
