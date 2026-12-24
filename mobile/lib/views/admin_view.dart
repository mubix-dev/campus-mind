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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        const SectionLabel('Users'),
        UsersSection(stats['users']),
        const SectionLabel('Daily use'),
        CheckinsChart(stats['use']['checkins_per_day']),
        Card(
          child: Column(
            children: [
              ValueRow('Days that were estimated', percent(stats['use']['estimated_percent'])),
              ValueRow('Still active after 7 days', percent(stats['use']['still_active_percent'])),
            ],
          ),
        ),
        const SectionLabel('Health, last 30 days'),
        HealthSection(stats['health']),
        const SectionLabel('Groups'),
        GroupCard('Age', stats['groups']['age']),
        GroupCard('Gender', stats['groups']['gender']),
        GroupCard('Country', stats['groups']['country']),
        const SectionLabel('System'),
        Card(
          child: Column(
            children: [
              ValueRow('Missions written by AI', '${stats['system']['ai_texts']}'),
              ValueRow('Ready-made missions', '${stats['system']['ready_texts']}'),
              ValueRow('Model version', '${stats['system']['model_version']}'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const MutedText(
          'Only totals are shown here. Names, emails and single days never reach this screen.',
          small: true,
          center: true,
        ),
      ],
    );
  }
}

String percent(dynamic value) => value == null ? '–' : '$value%';

class ValueRow extends StatelessWidget {
  const ValueRow(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(label),
      trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class UsersSection extends StatelessWidget {
  const UsersSection(this.users, {super.key});
  final Map<String, dynamic> users;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatTile(label: 'Total', value: '${users['total']}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(label: 'New this week', value: '${users['new_this_week']}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatTile(label: 'Checked in today', value: '${users['active_today']}'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatTile(label: 'Active in 7 days', value: '${users['active_week']}'),
            ),
          ],
        ),
      ],
    );
  }
}

class HealthSection extends StatelessWidget {
  const HealthSection(this.health, {super.key});
  final Map<String, dynamic>? health;

  @override
  Widget build(BuildContext context) {
    final health = this.health;
    if (health == null) {
      return const Card(
        child: ListTile(
          leading: Icon(Icons.lock_outline),
          title: Text('Hidden for now'),
          subtitle: Text('Health numbers appear when 5 or more people have data, so no one can be recognised.'),
        ),
      );
    }
    return Card(
      child: Column(
        children: [
          ValueRow('Average score', '${health['average_score']} / 10'),
          for (final band in ['good', 'moderate', 'at_risk']) ValueRow(bandLabel(band), percent(health['bands'][band])),
          for (final habit in habits)
            ValueRow(
              'Average ${habit.label.toLowerCase()}',
              habit.show((health['habits'][habit.key] as num).toDouble()),
            ),
        ],
      ),
    );
  }
}

class GroupCard extends StatelessWidget {
  const GroupCard(this.title, this.groups, {super.key});
  final String title;
  final List<dynamic> groups;

  String describe(dynamic group) {
    if (group['users'] == null) return 'Not enough users';
    final score = group['average_score'] == null ? 'no score yet' : 'avg ${group['average_score']}';
    return '${group['users']} users · $score';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          for (final group in groups) ValueRow(group['name'], describe(group)),
        ],
      ),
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
