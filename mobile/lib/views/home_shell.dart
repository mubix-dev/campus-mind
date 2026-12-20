import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/daily_viewmodel.dart';
import '../widgets/app_drawer.dart';
import 'history_view.dart';
import 'home_view.dart';
import 'profile_view.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.startTab = 0});
  final int startTab;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int tab = widget.startTab;
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    final daily = context.read<DailyViewModel>();
    lifecycle = AppLifecycleListener(onResume: daily.load);
    WidgetsBinding.instance.addPostFrameCallback((_) => daily.load());
  }

  @override
  void dispose() {
    lifecycle.dispose();
    super.dispose();
  }

  void selectTab(int index) => setState(() => tab = index);

  void newCheckIn() => Navigator.pushNamed(context, Routes.checkin);

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 600;
    const titles = ['CampusMind', 'History', 'Profile'];
    final pages = [
      HomeView(onSelectTab: selectTab),
      const HistoryView(),
      const ProfileView(),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(titles[tab])),
      drawer: AppDrawer(selectedTab: tab, onSelectTab: selectTab),

      body: isWide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: tab,
                  onDestinationSelected: selectTab,
                  labelType: NavigationRailLabelType.all,
                  leading: FloatingActionButton(elevation: 0, onPressed: newCheckIn, child: const Icon(Icons.add)),
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home_outlined), label: Text('Home')),
                    NavigationRailDestination(icon: Icon(Icons.trending_up), label: Text('History')),
                    NavigationRailDestination(icon: Icon(Icons.person_outline), label: Text('Profile')),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: pages[tab]),
              ],
            )
          : pages[tab],

      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: selectTab,
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.trending_up), label: 'History'),
                NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
              ],
            ),

      floatingActionButton: (!isWide && tab == 1)
          ? FloatingActionButton.extended(
              onPressed: newCheckIn,
              icon: const Icon(Icons.add),
              label: const Text("Today's check"),
            )
          : null,
    );
  }
}
