import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../routes.dart';
import '../viewmodels/assessment_viewmodel.dart';
import '../widgets/app_drawer.dart';
import 'history_view.dart';
import 'home_view.dart';
import 'profile_view.dart';

/// The main screen after login, with 3 tabs: Home, History, Profile.
/// Phones get a bottom navigation bar; wide screens (tablet / landscape)
/// get a navigation rail on the side. Both have the drawer.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, this.startTab = 0});
  final int startTab; // e.g. 1 opens straight on History

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int tab = widget.startTab;

  @override
  void initState() {
    super.initState();
    // Load the check-ins once the screen is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssessmentViewModel>().loadHistory();
    });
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

      // Wide screen: navigation rail + page side by side. Phone: just the page.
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
              label: const Text('New check-in'),
            )
          : null,
    );
  }
}
