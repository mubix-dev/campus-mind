import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../theme.dart';
import '../viewmodels/daily_viewmodel.dart';
import 'common_widgets.dart';

class CoachCard extends StatefulWidget {
  const CoachCard(this.log, {super.key});
  final DailyLog log;

  @override
  State<CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends State<CoachCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<DailyViewModel>().loadCoach(widget.log);
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DailyViewModel>();
    final log = vm.logs.firstWhere((item) => item.id == widget.log.id, orElse: () => widget.log);
    final coach = log.coach;
    Widget body;
    if (coach != null) {
      body = MissionText(coach);
    } else if (vm.coachLoading.contains(log.id)) {
      body = const Row(
        children: [
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Expanded(child: MutedText('Your coach is choosing a mission…')),
        ],
      );
    } else {
      body = TextButton.icon(
        onPressed: () => vm.loadCoach(log),
        icon: const Icon(Icons.refresh),
        label: const Text('Get my mission'),
      );
    }

    return TitledCard(title: 'Your mission', icon: Icons.flag_outlined, child: body);
  }
}

class MissionText extends StatelessWidget {
  const MissionText(this.coach, {super.key});
  final Coach coach;

  @override
  Widget build(BuildContext context) {
    final done = coach.previousDone;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(coach.mission, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        MutedText(coach.message),
        if (done != null) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                done ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 18,
                color: done ? AppColors.good : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(child: Text(done ? "Yesterday's mission: done" : "Yesterday's mission: not done yet")),
            ],
          ),
        ],
      ],
    );
  }
}
