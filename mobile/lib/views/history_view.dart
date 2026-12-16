import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/trend_chart.dart';

/// History tab: 30 d / 90 d / All filter, trend chart and the list of past check-ins.
class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  int? days = 30; // null = All

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssessmentViewModel>();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    if (!vm.historyLoaded) return const Center(child: CircularProgressIndicator());
    if (vm.historyError != null && vm.history.isEmpty) {
      return ErrorView(message: vm.historyError!, onRetry: vm.loadHistory);
    }

    // Only the check-ins inside the chosen time range (newest first).
    final now = DateTime.now();
    final items = [
      for (final item in vm.history)
        if (days == null || now.difference(item.createdAt).inDays < days!) item,
    ];
    final rangeName = days == null ? 'all time' : '$days days';

    return RefreshIndicator(
      onRefresh: vm.loadHistory,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96), // space for the button at the bottom
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: SegmentedButton<int?>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: 30, label: Text('30 d')),
                ButtonSegment(value: 90, label: Text('90 d')),
                ButtonSegment(value: null, label: Text('All')),
              ],
              selected: {days},
              onSelectionChanged: (set) => setState(() => days = set.first),
            ),
          ),
          const SizedBox(height: 16),

          if (items.isEmpty) ...[
            const SizedBox(height: 60),
            Icon(Icons.trending_up, size: 56, color: muted),
            const SizedBox(height: 12),
            Text(
              vm.history.isEmpty ? 'No check-ins yet' : 'No check-ins in the last $rangeName',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              vm.history.isEmpty ? 'Do your first one to start your trend.' : 'Try a longer time range.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted),
            ),
          ],

          // The chart needs at least 2 points. The list is newest first, so reverse it for the chart.
          if (items.length >= 2) ...[
            TrendChart(items: items.reversed.toList(), title: 'Score over $rangeName'),
            const SizedBox(height: 20),
          ],

          if (items.isNotEmpty) ...[
            Text('Past check-ins', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final item in items) HistoryTile(item),
          ],
        ],
      ),
    );
  }
}

/// One past check-in: colored score box, band and date.
class HistoryTile extends StatelessWidget {
  const HistoryTile(this.item, {super.key});
  final Assessment item;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.band(item.band);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: Container(
          width: 48,
          height: 48,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            item.score.toStringAsFixed(1),
            style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16),
          ),
        ),
        title: Text(bandLabel(item.band), style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(DateFormat('d MMM y · h:mm a').format(item.createdAt)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, Routes.result, arguments: item.id),
      ),
    );
  }
}
