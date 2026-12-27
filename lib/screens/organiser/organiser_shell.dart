import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../shared/profile_screen.dart';
import 'create_event_screen.dart';
import 'organiser_dashboard_screen.dart';

class OrganiserShell extends StatefulWidget {
  const OrganiserShell({super.key});

  @override
  State<OrganiserShell> createState() => _OrganiserShellState();
}

class _OrganiserShellState extends State<OrganiserShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      OrganiserDashboardScreen(onPostEventTap: () => setState(() => _index = 1)),
      CreateEventScreen(onPublished: () => setState(() => _index = 0)),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_index],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          backgroundColor: AppColors.white,
          indicatorColor: AppColors.primarySoft,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon:
                  Icon(Icons.dashboard_rounded, color: AppColors.primary),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline_rounded),
              selectedIcon:
                  Icon(Icons.add_circle_rounded, color: AppColors.primary),
              label: 'Post Event',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon:
                  Icon(Icons.person_rounded, color: AppColors.primary),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
