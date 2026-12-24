import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_fields.dart';

class SetupView extends StatefulWidget {
  const SetupView({super.key});

  @override
  State<SetupView> createState() => _SetupViewState();
}

class _SetupViewState extends State<SetupView> {
  late final details = PersonalDetails(context.read<AuthViewModel>().user);
  late final AppLifecycleListener lifecycle;
  TimeOfDay time = const TimeOfDay(hour: 21, minute: 0);
  int step = 0;

  static const titles = ['About you', 'Let your phone do the work', 'Your daily check'];

  @override
  void initState() {
    super.initState();
    final daily = context.read<DailyViewModel>();
    lifecycle = AppLifecycleListener(onResume: daily.checkUsageAccess);
    WidgetsBinding.instance.addPostFrameCallback((_) => daily.checkUsageAccess());
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  Future<void> next() async {
    if (step == 0) {
      if (details.gender == null) return showMessage(context, 'Please select your gender');
      final auth = context.read<AuthViewModel>();
      final ok = await auth.updateDetails(details);
      if (!mounted) return;
      if (!ok) return showMessage(context, auth.error!);
    }
    if (step < 2) {
      setState(() => step++);
    } else {
      await finish();
    }
  }

  Future<void> finish() async {
    final allowed = await context.read<SettingsViewModel>().setDailyTime(time);
    if (!mounted) return;
    if (!allowed) showMessage(context, 'Notifications are off, so CampusMind cannot ask you each day.');
    Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null) setState(() => time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().isLoading;
    final allowed = context.watch<DailyViewModel>().usageAccess;

    Widget content;
    if (step == 0) {
      content = PersonalDetailsFields(details: details, onChanged: () => setState(() {}));
    } else if (step == 1) {
      content = PhoneAccessStep(allowed: allowed);
    } else {
      content = DailyTimeStep(time: time, onPick: pickTime);
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
        key: ValueKey(step),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(titles[step], style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          content,
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Row(
            children: [
              if (step > 0) ...[
                Expanded(
                  child: OutlinedButton(onPressed: () => setState(() => step--), child: const Text('Back')),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                flex: 2,
                child: LoadingButton(
                  label: step == 2 ? 'Start' : (step == 1 && !allowed ? 'Skip for now' : 'Next'),
                  loading: loading,
                  onPressed: next,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PhoneAccessStep extends StatelessWidget {
  const PhoneAccessStep({super.key, required this.allowed});
  final bool allowed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('CampusMind reads two numbers from your phone, so you never have to type them:'),
        const SizedBox(height: 16),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconBox(Icons.smartphone_outlined),
          title: Text('Time on social media apps'),
        ),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: IconBox(Icons.lock_open_outlined),
          title: Text('How often you unlock your phone'),
        ),
        const SizedBox(height: 8),
        const MutedText(
          'Only these two totals leave your phone. It never reads your messages or what you look at. '
          'The admin of CampusMind only sees totals for groups of 5 or more people, never you.',
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: allowed ? null : context.read<DailyViewModel>().askUsageAccess,
          icon: Icon(allowed ? Icons.check_circle_outline : Icons.settings_outlined),
          label: Text(allowed ? 'Access is on' : 'Turn on access'),
        ),
        if (!allowed) ...[
          const SizedBox(height: 16),
          const MutedText(
            'Is the switch blocked? Open your phone settings > Apps > CampusMind, tap the three dots '
            'and choose "Allow restricted settings". Then try again.',
          ),
        ],
      ],
    );
  }
}

class DailyTimeStep extends StatelessWidget {
  const DailyTimeStep({super.key, required this.time, required this.onPick});
  final TimeOfDay time;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'At this time every day, a notification asks four quick questions: stress, sleep, study and activity. '
          'Then your score appears in the same notification.',
        ),
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: const IconBox(Icons.notifications_outlined),
            title: const Text('Ask me every day at'),
            trailing: Text(time.format(context), style: Theme.of(context).textTheme.titleLarge),
            onTap: onPick,
          ),
        ),
        const SizedBox(height: 16),
        const MutedText(
          'If the question does not arrive: open your phone settings > Apps > CampusMind. Under Battery, '
          'choose "No restrictions". On Xiaomi, Redmi and POCO phones, also turn on "Autostart".',
        ),
      ],
    );
  }
}
