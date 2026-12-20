import 'package:flutter/material.dart';

import '../locator.dart';
import '../models.dart';
import '../services/phone_data_service.dart';
import '../services/reminder_service.dart';
import '../widgets/dialogs.dart';

class PhoneTestView extends StatefulWidget {
  const PhoneTestView({super.key});

  @override
  State<PhoneTestView> createState() => _PhoneTestViewState();
}

class _PhoneTestViewState extends State<PhoneTestView> {
  final phone = locator<PhoneDataService>();
  final reminders = locator<ReminderService>();

  bool usageAccess = false;
  PhoneDay? today;
  PhoneDay? last24Hours;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    final now = DateTime.now();
    final access = await phone.hasUsageAccess();
    final sinceMidnight = await phone.read(DateTime(now.year, now.month, now.day), now);
    final fullDay = await phone.read(now.subtract(const Duration(hours: 24)), now);
    if (!mounted) return;
    setState(() {
      usageAccess = access;
      today = sinceMidnight;
      last24Hours = fullDay;
    });
  }

  Future<void> sendNow() async {
    if (await reminders.askPermission()) await reminders.ask(dailyQuestions.first);
  }

  Future<void> pickTime() async {
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null || !await reminders.askPermission()) return;
    await reminders.scheduleDaily(time);
    if (mounted) showMessage(context, 'Daily question set for ${time.format(context)}');
  }

  String minutes(Duration time) => '${time.inHours} h ${time.inMinutes % 60} min';

  Widget dayCard(String title, PhoneDay? day) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('Social media: ${day?.socialHours?.toStringAsFixed(1) ?? '?'} h'),
            for (final app in (day?.apps ?? {}).entries) Text('    ${app.key}: ${minutes(app.value)}'),
            Text('Unlocks: ${day?.unlocks ?? '?'}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phone data test'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: refresh)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton(
            onPressed: phone.askUsageAccess,
            child: Text(usageAccess ? '1. Usage access is on' : '1. Allow usage access'),
          ),
          const SizedBox(height: 8),
          FilledButton(onPressed: sendNow, child: const Text('2. Send the question now')),
          const SizedBox(height: 8),
          FilledButton(onPressed: pickTime, child: const Text('3. Choose the daily time')),
          const SizedBox(height: 16),
          dayCard('Today since midnight', today),
          const SizedBox(height: 8),
          dayCard('Last 24 hours', last24Hours),
        ],
      ),
    );
  }
}
