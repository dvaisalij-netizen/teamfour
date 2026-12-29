import 'package:flutter/material.dart';
import '../state/app_controller.dart';

class ResponsiveShell extends StatelessWidget {
  final AppController controller;
  final List<Widget> pages;

  const ResponsiveShell({
    super.key,
    required this.controller,
    required this.pages,
  });

  @override
  Widget build(BuildContext context) {
    final s = controller.strings;
    final destinations = [
      NavigationDestination(
        icon: const Icon(Icons.dashboard_outlined),
        selectedIcon: const Icon(Icons.dashboard_rounded),
        label: s.t('nav_dashboard'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.apartment_outlined),
        selectedIcon: const Icon(Icons.apartment_rounded),
        label: s.t('nav_buildings'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.map_outlined),
        selectedIcon: const Icon(Icons.map_rounded),
        label: s.t('nav_map'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.analytics_outlined),
        selectedIcon: const Icon(Icons.analytics_rounded),
        label: s.t('nav_insights'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline_rounded),
        selectedIcon: const Icon(Icons.person_rounded),
        label: s.t('nav_profile'),
      ),
    ];

    final isTablet = MediaQuery.sizeOf(context).width >= 720;

    if (isTablet) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: controller.navIndex,
              onDestinationSelected: controller.setNavIndex,
              labelType: NavigationRailLabelType.all,
              destinations: destinations
                  .map(
                    (d) => NavigationRailDestination(
                      icon: d.icon,
                      selectedIcon: d.selectedIcon,
                      label: Text(d.label),
                    ),
                  )
                  .toList(),
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(
                index: controller.navIndex,
                children: pages,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(
        index: controller.navIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: controller.navIndex,
        onDestinationSelected: controller.setNavIndex,
        destinations: destinations,
      ),
    );
  }
}
