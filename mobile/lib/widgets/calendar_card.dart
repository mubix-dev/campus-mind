import 'package:flutter/material.dart';

import '../models.dart';
import '../routes.dart';
import '../theme.dart';
import 'common_widgets.dart';

class CalendarCard extends StatelessWidget {
  const CalendarCard(this.logs, {super.key});
  final List<DailyLog> logs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(today.year, today.month, today.day - today.weekday + 1 - 28);
    final byDay = {for (final log in logs) log.date: log};

    Widget cell(DateTime day) {
      final log = byDay[day];
      final color = log == null ? null : AppColors.band(log.band);
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: log == null ? null : () => Navigator.pushNamed(context, Routes.result, arguments: log.id),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color?.withValues(alpha: 0.25),
            border: day == today ? Border.all(color: theme.colorScheme.primary, width: 2) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${day.day}',
            style: TextStyle(
              color: day.isAfter(today) ? muted.withValues(alpha: 0.4) : color ?? muted,
              fontWeight: log == null ? FontWeight.normal : FontWeight.w800,
            ),
          ),
        ),
      );
    }

    return TitledCard(
      title: 'Last 5 weeks',
      child: Column(
        children: [
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (final name in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Center(
                  child: Text(
                    name,
                    style: TextStyle(color: muted, fontWeight: FontWeight.w700),
                  ),
                ),
              for (var i = 0; i < 35; i++) cell(DateTime(start.year, start.month, start.day + i)),
            ],
          ),
          const SizedBox(height: 8),
          const MutedText('Colour shows the band of each day. Tap a day to open it.', small: true),
        ],
      ),
    );
  }
}
