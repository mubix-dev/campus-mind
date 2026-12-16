import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../viewmodels/checkin_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_fields.dart';
import '../widgets/review_sheet.dart';

/// The check-in form in 3 steps. The last step opens the "Review answers" sheet.
class CheckInView extends StatefulWidget {
  const CheckInView({super.key});

  @override
  State<CheckInView> createState() => _CheckInViewState();
}

class _CheckInViewState extends State<CheckInView> {
  int step = 0; // 0, 1 or 2

  static const titles = ['About you', 'Phone & social media', 'Study, sleep & stress'];
  static const subtitles = [
    'A few basics. You only change these if something changed.',
    'Answer for a typical day this week.',
    'Your daily habits and how you feel.',
  ];
  static const nextLabels = ['Next: phone & social', 'Next: study & sleep', 'Review answers'];

  // ---------------- Buttons ----------------

  void next() {
    if (step == 0 && context.read<CheckInViewModel>().gender == null) {
      showMessage(context, 'Please select your gender');
    } else if (step < 2) {
      setState(() => step++);
    } else {
      openReview();
    }
  }

  void back() {
    if (step == 0) {
      Navigator.pop(context);
    } else {
      setState(() => step--);
    }
  }

  /// Check the form, then open the "Review answers" sheet.
  void openReview() {
    final vm = context.read<CheckInViewModel>();
    final problem = vm.validate();
    if (problem != null) {
      showMessage(context, problem);
      return;
    }
    vm.error = null; // don't show an old error
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ReviewSheet(onSubmit: submit),
    );
  }

  /// Send the answers, then show the result.
  Future<void> submit() async {
    final assessments = context.read<AssessmentViewModel>();
    final navigator = Navigator.of(context);

    final result = await context.read<CheckInViewModel>().submit();
    if (result == null) return; // it failed: the sheet shows the error

    assessments.current = result; // the Result screen shows it straight away
    assessments.loadHistory(); // refresh Home and History

    // Open the result and close the sheet and this form, so "Done" goes back to Home.
    navigator.pushNamedAndRemoveUntil(
      Routes.result,
      ModalRoute.withName(Routes.home),
      arguments: result.id,
    );
  }

  // ---------------- The questions of each step ----------------

  List<Widget> aboutYou(CheckInViewModel vm) {
    return [
      Dropdown(
        label: 'Age',
        value: '${vm.age}',
        items: CheckInOptions.ages,
        onChanged: (value) => vm.update(() => vm.age = int.parse(value)),
      ),
      ButtonChoice(
        label: 'Gender',
        options: CheckInOptions.genders,
        selected: vm.gender,
        onChanged: (value) => vm.update(() => vm.gender = value),
      ),
      Dropdown(
        label: 'Country',
        value: vm.country,
        items: CheckInOptions.countries,
        onChanged: (value) => vm.update(() => vm.country = value),
      ),
      Dropdown(
        label: 'Academic level',
        value: vm.academicLevel,
        items: CheckInOptions.academicLevels,
        onChanged: (value) => vm.update(() => vm.academicLevel = value),
      ),
    ];
  }

  List<Widget> phoneUse(CheckInViewModel vm) {
    return [
      ChipChoice(
        label: 'Which app do you use most?',
        options: CheckInOptions.platforms,
        selected: vm.platform,
        onChanged: (value) => vm.update(() => vm.platform = value),
      ),
      Dropdown(
        label: 'Mainly for?',
        value: vm.purpose,
        items: CheckInOptions.purposes,
        onChanged: (value) => vm.update(() => vm.purpose = value),
      ),
      SliderField(
        label: 'Hours on social media per day',
        unit: ' h',
        value: vm.usageHours,
        max: 16,
        onChanged: (value) => vm.update(() => vm.usageHours = value),
      ),
      SliderField(
        label: 'Phone unlocks per day',
        value: vm.dailyUnlocks,
        max: 400,
        step: 10,
        tip: 'Tip: Android shows this under Digital Wellbeing.',
        onChanged: (value) => vm.update(() => vm.dailyUnlocks = value),
      ),
    ];
  }

  List<Widget> habits(CheckInViewModel vm) {
    return [
      SliderField(
        label: 'Study per day',
        unit: ' h',
        value: vm.studyHours,
        max: 14,
        onChanged: (value) => vm.update(() => vm.studyHours = value),
      ),
      SliderField(
        label: 'Physical activity per day',
        unit: ' h',
        value: vm.activityHours,
        max: 6,
        onChanged: (value) => vm.update(() => vm.activityHours = value),
      ),
      SliderField(
        label: 'Sleep per night',
        unit: ' h',
        value: vm.sleepHours,
        min: 2,
        max: 12,
        onChanged: (value) => vm.update(() => vm.sleepHours = value),
      ),
      ButtonChoice(
        label: 'Stress level this week',
        options: CheckInOptions.stressLevels,
        selected: vm.stressLevel,
        onChanged: (value) => vm.update(() => vm.stressLevel = value),
      ),
    ];
  }

  // ---------------- The screen ----------------

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CheckInViewModel>();
    final theme = Theme.of(context);

    List<Widget> questions;
    if (step == 0) {
      questions = aboutYou(vm);
    } else if (step == 1) {
      questions = phoneUse(vm);
    } else {
      questions = habits(vm);
    }

    // The phone's back gesture goes one step back instead of leaving the form.
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Close',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text('Step ${step + 1} of 3'),
          centerTitle: true,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: ProgressBars(filled: step + 1, total: 3),
            ),
          ),
        ),
        body: ListView(
          key: ValueKey(step), // every step starts scrolled to the top
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Text(titles[step], style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(subtitles[step], style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 20),
            for (final question in questions)
              Padding(padding: const EdgeInsets.only(bottom: 18), child: question),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: back, child: const Text('Back'))),
                const SizedBox(width: 12),
                Expanded(flex: 2, child: FilledButton(onPressed: next, child: Text(nextLabels[step]))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
