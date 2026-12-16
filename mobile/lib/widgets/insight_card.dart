import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodels/assessment_viewmodel.dart';

/// The AI insight for the result being viewed: loading → error → content.
class InsightCard extends StatelessWidget {
  const InsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssessmentViewModel>();
    final insight = vm.current?.insight;
    final theme = Theme.of(context);

    Widget content;
    if (vm.insightLoading || (insight == null && vm.insightError == null)) {
      content = const Row(
        children: [
          SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
          SizedBox(width: 14),
          Expanded(child: Text('Writing your personal insight… this can take up to 20 seconds.')),
        ],
      );
    } else if (insight == null) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Couldn't load your insight. ${vm.insightError}"),
          TextButton.icon(onPressed: vm.loadInsight, icon: const Icon(Icons.refresh), label: const Text('Try again')),
        ],
      );
    } else {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(insight.summary, style: theme.textTheme.bodyLarge),
          if (insight.riskFactors.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Main factors', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            for (final factor in insight.riskFactors) Text('•  $factor'),
          ],
          const SizedBox(height: 16),
          Text('Try this week', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          for (var i = 0; i < insight.recommendations.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 11,
                    backgroundColor: theme.colorScheme.primary,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: theme.colorScheme.onPrimary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(insight.recommendations[i])),
                ],
              ),
            ),
        ],
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.auto_awesome, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text("What's driving your score", style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 14),
            content,
          ],
        ),
      ),
    );
  }
}
