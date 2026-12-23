import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../widgets/common_widgets.dart';
import '../widgets/dialogs.dart';
import '../widgets/form_fields.dart';

class GoalsView extends StatefulWidget {
  const GoalsView({super.key});

  @override
  State<GoalsView> createState() => _GoalsViewState();
}

class _GoalsViewState extends State<GoalsView> {
  late final goals = {
    for (final habit in habits) habit.key: habit.goalOf(context.read<AuthViewModel>().user).clamp(habit.min, habit.max),
  };

  Future<void> save() async {
    final auth = context.read<AuthViewModel>();
    final ok = await auth.updateGoals({
      for (final habit in habits) habit.key: habit.key == 'unlocks' ? goals[habit.key]!.round() : goals[habit.key]!,
    });
    if (!mounted) return;
    if (!ok) return showMessage(context, auth.error!);
    showMessage(context, 'Goals saved');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthViewModel>().isLoading;
    return Scaffold(
      appBar: AppBar(title: const Text('My goals')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Your goals decide which habit your daily mission is about. They do not change your score.',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          for (final habit in habits)
            SliderField(
              label: '${habit.label} ${habit.atMost ? 'at most' : 'at least'}',
              value: goals[habit.key]!.toDouble(),
              min: habit.min,
              max: habit.max,
              step: habit.step,
              unit: habit.unit.isEmpty ? '' : ' ${habit.unit}',
              onChanged: (value) => setState(() => goals[habit.key] = value),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: LoadingButton(label: 'Save goals', loading: loading, onPressed: save),
        ),
      ),
    );
  }
}
