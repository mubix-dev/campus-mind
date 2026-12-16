import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/helpline.dart';
import '../widgets/insight_card.dart';
import '../widgets/score_gauge.dart';

/// Shows one check-in: score gauge, helpline, AI insight and the answers.
/// Opened with: Navigator.pushNamed(context, Routes.result, arguments: id)
class ResultView extends StatefulWidget {
  const ResultView({super.key, required this.id});
  final int id;

  @override
  State<ResultView> createState() => _ResultViewState();
}

class _ResultViewState extends State<ResultView> {
  @override
  void initState() {
    super.initState();
    final vm = context.read<AssessmentViewModel>();
    // Load after the first frame (we can't notify listeners while building).
    WidgetsBinding.instance.addPostFrameCallback((_) => vm.openResult(widget.id));
  }

  /// Opens the phone's share menu (WhatsApp, email…) with a short text.
  void share(Assessment result) {
    final date = DateFormat('d MMM y').format(result.createdAt);
    SharePlus.instance.share(ShareParams(
      text: 'My CampusMind wellbeing score on $date: '
          '${result.score.toStringAsFixed(1)}/10 (${bandLabel(result.band)}).',
    ));
  }

  Widget loadingOrError(AssessmentViewModel vm) {
    if (vm.resultError == null) return const Center(child: CircularProgressIndicator());
    return ErrorView(message: vm.resultError!, onRetry: () => vm.openResult(widget.id));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AssessmentViewModel>();
    // Ignore a result that was opened before this one.
    final result = vm.current?.id == widget.id ? vm.current : null;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your result'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'What does my score mean?',
            icon: const Icon(Icons.info_outline),
            onPressed: () => showBandInfoSheet(context),
          ),
          if (result != null)
            IconButton(tooltip: 'Share', icon: const Icon(Icons.ios_share), onPressed: () => share(result)),
        ],
      ),
      body: result == null
          ? loadingOrError(vm)
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                ScoreGaugeCard(result),
                const SizedBox(height: 16),
                // "This is a self-assessment…" note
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
                if (result.band == 'at_risk') ...[
                  const HelpCard(),
                  const SizedBox(height: 16),
                ],
                const InsightCard(),
                const SizedBox(height: 16),
                AnswersCard(result),
              ],
            ),
      // "See history" / "Done"
      bottomNavigationBar: result == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        // Open the main screen on the History tab (1).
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

/// Grid with the main answers of this check-in (sleep, social media, …).
class AnswersCard extends StatelessWidget {
  const AnswersCard(this.result, {super.key});
  final Assessment result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // One small tile per answer.
    Widget tile(IconData icon, String label, String value) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(height: 6),
          Text(value, style: theme.textTheme.titleMedium),
          Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ],
      );
    }

    // Only show the answers the backend sent back.
    final tiles = [
      if (result.sleepHours != null) tile(Icons.bedtime_outlined, 'Sleep', '${result.sleepHours} h'),
      if (result.usageHours != null) tile(Icons.smartphone_outlined, 'Social media', '${result.usageHours} h'),
      if (result.dailyUnlocks != null) tile(Icons.lock_open_outlined, 'Unlocks', '${result.dailyUnlocks}'),
      if (result.studyHours != null) tile(Icons.menu_book_outlined, 'Study', '${result.studyHours} h'),
      if (result.activityHours != null) tile(Icons.directions_run, 'Activity', '${result.activityHours} h'),
      if (result.stressLevel != null) tile(Icons.mood_outlined, 'Stress', result.stressLevel!),
    ];
    if (tiles.isEmpty) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your answers', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.1,
              children: tiles,
            ),
          ],
        ),
      ),
    );
  }
}
