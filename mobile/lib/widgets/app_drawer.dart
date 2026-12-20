import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/auth_viewmodel.dart';
import 'common_widgets.dart';
import 'dialogs.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key, required this.selectedTab, required this.onSelectTab});

  final int selectedTab;
  final ValueChanged<int> onSelectTab;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final theme = Theme.of(context);

    void open(String route) {
      Navigator.pop(context);
      Navigator.pushNamed(context, route);
    }

    Widget link(IconData icon, String title, VoidCallback onTap) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 28),
        leading: Icon(icon),
        title: Text(title),
        onTap: onTap,
      );
    }

    return NavigationDrawer(
      selectedIndex: selectedTab,
      onDestinationSelected: (index) {
        Navigator.pop(context);
        onSelectTab(index);
      },
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(user: user, radius: 32),
              const SizedBox(height: 12),
              Text(user?.name ?? '', style: theme.textTheme.titleMedium),
              Text(user?.email ?? '', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
        const Divider(indent: 28, endIndent: 28),
        const NavigationDrawerDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
        const NavigationDrawerDestination(icon: Icon(Icons.trending_up), label: Text('History')),
        const NavigationDrawerDestination(icon: Icon(Icons.person_outline), label: Text('Profile')),
        const Divider(indent: 28, endIndent: 28),
        link(Icons.add_task, "Today's check", () => open(Routes.checkin)),
        link(Icons.settings_outlined, 'Settings', () => open(Routes.settings)),
        link(Icons.help_outline, 'About & help', () => open(Routes.about)),
        const Divider(indent: 28, endIndent: 28),
        link(Icons.logout, 'Log out', () => confirmLogout(context)),
      ],
    );
  }
}
