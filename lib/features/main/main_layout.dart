import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/app_scaffold.dart';
import '../../core/controllers/navigation_controller.dart';
import '../../core/theme/design_tokens.dart';
import '../dashboard/views/dashboard_page.dart';
import '../learning/views/learning_page.dart';
import '../settings/views/settings_page.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  static final List<Widget> _pages = [
    const DashboardPage(),
    const LearningPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = Get.put(NavigationController());

    return AppScaffold(
      useSafeArea: false,
      padding: EdgeInsets.zero,
      body: Obx(() => IndexedStack(index: nav.currentIndex, children: _pages)),
      bottomNavigationBar: _BottomNavBar(nav: nav),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  const _BottomNavBar({required this.nav});
  final NavigationController nav;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Obx(
      () => Container(
        decoration: BoxDecoration(boxShadow: AppShadows.soft),
        child: NavigationBar(
          selectedIndex: nav.currentIndex,
          onDestinationSelected: nav.changeTab,
          backgroundColor: scheme.surface,
          indicatorColor: scheme.primary.withValues(alpha: 0.12),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_rounded),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.school_rounded),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_rounded),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
