import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../widgets/coach_card.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';
import '../widgets/habits_card.dart';
import '../widgets/score_gauge.dart';

class ResultView extends StatelessWidget {
  const ResultView({super.key, required this.id});
  final int id;

  void share(DailyLog log) {
    final date = DateFormat('d MMM y').format(log.date);
    SharePlus.instance.share(ShareParams(
      text: 'My CampusMind wellbeing score on $date: '
          '${log.score.toStringAsFixed(1)}/10 (${bandLabel(log.band)}).',
    ));
  }

  @override
  Widget build(BuildContext context) {
    final daily = context.watch<DailyViewModel>();
    final matches = daily.logs.where((log) => log.id == id);
    final log = matches.isEmpty ? null : matches.first;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your day'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'What does my score mean?',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showBandInfoSheet(context),
          ),
          if (log != null)
            IconButton(tooltip: 'Share', icon: const Icon(Icons.ios_share), onPressed: () => share(log)),
        ],
      ),
      body: log == null
          ? ErrorView(message: "Couldn't load this day.", onRetry: daily.load)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ScoreGaugeCard(log),
                const SizedBox(height: 16),
                CoachCard(log),
                const SizedBox(height: 16),
                HabitsCard(log),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 18, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'This is a self-assessment, not a diagnosis. If you feel you need support, '
                          'the helpline below is free and confidential.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const HelplineCard(),
                const SizedBox(height: 16),
                if (log.band == 'at_risk') ...[
                  const HelpCard(),
                  const SizedBox(height: 16),
                ],
              ],
            ),
      bottomNavigationBar: log == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false, arguments: 1),
                        child: const Text('See history'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Done')),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
