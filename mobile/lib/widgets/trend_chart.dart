import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models.dart';
import '../theme.dart';

class TrendChart extends StatelessWidget {
  const TrendChart({super.key, required this.items, required this.title});
  final List<DailyLog> items;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant);
    final lineColor = theme.colorScheme.primary;
    final showDateEvery = (items.length / 4).ceil();

    final change = items.last.score - items.first.score;

    double weekAverage(DailyLog day) {
      final week = [
        for (final item in items)
          if (!item.date.isAfter(day.date) && day.date.difference(item.date).inDays < 7) item.score,
      ];
      return week.reduce((a, b) => a + b) / week.length;
    }

    final up = change >= 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: Row(
                children: [
                  Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                  Text(
                    '${up ? '▲' : '▼'} ${change.abs().toStringAsFixed(1)} overall',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: up ? AppColors.good : AppColors.atRisk,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 16),
              child: Text('Solid line: daily score · Dashed line: 7-day average', style: muted),
            ),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 10,
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(drawVerticalLine: false, horizontalInterval: 5),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 5,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) => Text('${value.toInt()}', style: muted),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 26,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i >= items.length || i % showDateEvery != 0) return const SizedBox();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(DateFormat('d MMM').format(items[i].date), style: muted),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [for (var i = 0; i < items.length; i++) FlSpot(i.toDouble(), items[i].score)],
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: lineColor,
                      barWidth: 3,
                      dotData: FlDotData(
                        getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.band(items[index].band),
                          strokeWidth: 2,
                          strokeColor: theme.colorScheme.surface,
                        ),
                      ),
                      belowBarData: BarAreaData(show: true, color: lineColor.withValues(alpha: 0.12)),
                    ),
                    LineChartBarData(
                      spots: [for (var i = 0; i < items.length; i++) FlSpot(i.toDouble(), weekAverage(items[i]))],
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: theme.colorScheme.onSurfaceVariant,
                      barWidth: 2,
                      dashArray: [6, 4],
                      dotData: const FlDotData(show: false),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
