import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/checkin_viewmodel.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/form_fields.dart';

class CheckInView extends StatelessWidget {
  const CheckInView({super.key});

  Future<void> submit(BuildContext context) async {
    final log = await context.read<CheckInViewModel>().submit();
    if (log == null || !context.mounted) return;
    await context.read<DailyViewModel>().load();
    if (!context.mounted) return;
    Navigator.pushReplacementNamed(context, Routes.result, arguments: log.id);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CheckInViewModel>();
    final usageAccess = context.watch<DailyViewModel>().usageAccess;

    final questions = [
      ButtonChoice(
        label: 'How stressed were you today?',
        options: CheckInOptions.stressLevels,
        selected: vm.stressLevel,
        onChanged: (value) => vm.update(() => vm.stressLevel = value),
      ),
      SliderField(
        label: 'Sleep last night',
        unit: ' h',
        value: vm.sleepHours,
        min: 2,
        max: 12,
        onChanged: (value) => vm.update(() => vm.sleepHours = value),
      ),
      SliderField(
        label: 'Study today',
        unit: ' h',
        value: vm.studyHours,
        max: 14,
        onChanged: (value) => vm.update(() => vm.studyHours = value),
      ),
      SliderField(
        label: 'Physical activity today',
        unit: ' h',
        value: vm.activityHours,
        max: 6,
        onChanged: (value) => vm.update(() => vm.activityHours = value),
      ),
      if (!usageAccess) ...[
        SliderField(
          label: 'Social media today',
          unit: ' h',
          value: vm.socialHours,
          max: 16,
          onChanged: (value) => vm.update(() => vm.socialHours = value),
        ),
        SliderField(
          label: 'Phone unlocks today',
          value: vm.unlocks,
          max: 400,
          step: 10,
          tip: 'Android shows this under Digital Wellbeing.',
          onChanged: (value) => vm.update(() => vm.unlocks = value),
        ),
      ],
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Today's check")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          if (usageAccess) ...[
            Text(
              'Your social media time and unlocks come from your phone.',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
          ],
          for (final question in questions)
            Padding(padding: const EdgeInsets.only(bottom: 18), child: question),
          ErrorText(vm.error),
          LoadingButton(label: 'Get my score', loading: vm.isLoading, onPressed: () => submit(context)),
        ],
      ),
    );
  }
}
