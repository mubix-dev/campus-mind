import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/admin_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<AdminViewModel>().load());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AdminViewModel>();
    final stats = vm.stats;

    Widget body;
    if (stats == null && vm.error != null) {
      body = ErrorView(message: vm.error!, onRetry: vm.load);
    } else if (stats == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = RefreshIndicator(onRefresh: vm.load, child: AdminStats(stats));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin dashboard'),
        actions: [
          IconButton(tooltip: 'Refresh', icon: const Icon(Icons.refresh), onPressed: vm.load),
          IconButton(tooltip: 'Log out', icon: const Icon(Icons.logout), onPressed: () => confirmLogout(context)),
        ],
      ),
      body: body,
    );
  }
}

class AdminStats extends StatelessWidget {
  const AdminStats(this.stats, {super.key});
  final Map<String, dynamic> stats;

  String percent(dynamic value) => value == null ? '–' : '$value%';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final users = stats['users'];
    final use = stats['use'];
    final health = stats['health'];
    final system = stats['system'];

    Widget row(String label, String value) {
      return ListTile(dense: true, title: Text(label), trailing: Text(value, style: theme.textTheme.titleMedium));
    }

    Widget tiles(List<StatTile> items) {
      return Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: items[i]),
          ],
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        const SectionLabel('Users'),
        tiles([
          StatTile(label: 'Total', value: '${users['total']}'),
          StatTile(label: 'New this week', value: '${users['new_this_week']}'),
        ]),
        const SizedBox(height: 12),
        tiles([
          StatTile(label: 'Checked in today', value: '${users['active_today']}'),
          StatTile(label: 'Active in 7 days', value: '${users['active_week']}'),
        ]),

        const SectionLabel('Daily use'),
        CheckinsChart(use['checkins_per_day']),
        Card(
          child: Column(
            children: [
              row('Days that were estimated', percent(use['estimated_percent'])),
              row('Still active after 7 days', percent(use['still_active_percent'])),
            ],
          ),
        ),

        const SectionLabel('Health, last 30 days'),
        if (health == null)
          const Card(
            child: ListTile(
              leading: Icon(Icons.lock_outline),
              title: Text('Hidden for now'),
              subtitle: Text('Health numbers appear when 5 or more people have data, so no one can be recognised.'),
            ),
          )
        else
          Card(
            child: Column(
              children: [
                row('Average score', '${health['average_score']} / 10'),
                for (final band in ['good', 'moderate', 'at_risk'])
                  row(bandLabel(band), percent(health['bands'][band])),
                for (final habit in habits)
                  row('Average ${habit.label.toLowerCase()}',
                      habit.show((health['habits'][habit.key] as num).toDouble())),
              ],
            ),
          ),

        const SectionLabel('Groups'),
        for (final group in [('age', 'Age'), ('gender', 'Gender'), ('country', 'Country')])
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: Text(group.$2, style: theme.textTheme.titleMedium),
                ),
                for (final item in stats['groups'][group.$1])
                  row(
                    item['name'],
                    item['users'] == null
                        ? 'Not enough users'
                        : '${item['users']} users · ${item['average_score'] == null ? 'no score yet' : 'avg ${item['average_score']}'}',
                  ),
              ],
            ),
          ),

        const SectionLabel('System'),
        Card(
          child: Column(
            children: [
              row('Missions written by AI', '${system['ai_texts']}'),
              row('Ready-made missions', '${system['ready_texts']}'),
              row('Model version', '${system['model_version']}'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Only totals are shown here. Names, emails and single days never reach this screen.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}

class CheckinsChart extends StatelessWidget {
  const CheckinsChart(this.days, {super.key});
  final List<dynamic> days;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 16),
              child: Text('Check-ins per day, last 14 days', style: theme.textTheme.titleMedium),
            ),
            SizedBox(
              height: 160,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(drawVerticalLine: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) =>
                            value % 1 == 0 ? Text('${value.toInt()}', style: muted) : const SizedBox(),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 22,
                        getTitlesWidget: (value, meta) {
                          final i = value.toInt();
                          if (i % 3 != 0) return const SizedBox();
                          return Text(days[i]['date'].substring(8), style: muted);
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < days.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: (days[i]['count'] as num).toDouble(),
                            color: theme.colorScheme.primary,
                            width: 10,
                          ),
                        ],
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
