import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../services/api_service.dart';
import '../viewmodels/settings_viewmodel.dart';
import '../widgets/common_widgets.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsViewModel>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Appearance', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('System')),
                        ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
                        ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
                      ],
                      selected: {settings.themeMode},
                      onSelectionChanged: (set) => settings.setThemeMode(set.first),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Saved on this phone, so it stays the same next time you open the app.',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.dns_outlined),
                  title: Text('Server'),
                  subtitle: Text(apiBaseUrl),
                ),
                MenuTile(
                  'Phone data test',
                  icon: Icons.science_outlined,
                  onTap: () => Navigator.pushNamed(context, Routes.phoneTest),
                ),
                MenuTile(
                  'About & help',
                  icon: Icons.help_outline,
                  onTap: () => Navigator.pushNamed(context, Routes.about),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
