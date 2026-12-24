import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'decisions_screen.dart';
import 'prepare_screen.dart';
import 'respond_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
  }

  Widget _badgedIcon(
    IconData icon, {
    int count = 0,
    bool showAlertDot = false,
    Color badgeColor = AppTheme.warningAmber,
  }) {
    if (showAlertDot) {
      return Badge(
        backgroundColor: AppTheme.alertCrimson,
        child: Icon(icon),
      );
    }
    if (count > 0) {
      return Badge.count(
        count: count > 9 ? 9 : count,
        backgroundColor: badgeColor,
        child: Icon(icon),
      );
    }
    return Icon(icon);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final hasEmergency = controller.hasActiveFireEmergency;
    final unreadAlerts = controller.unacknowledgedAlertsCount;
    final pendingChecks =
        controller.checklistItems.length - controller.checklistCompletedCount;
    final scheme = Theme.of(context).colorScheme;

    final screens = <Widget>[
      DashboardScreen(onSelectTab: _selectTab),
      const PrepareScreen(),
      const RespondScreen(),
      const DecisionsScreen(),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= 720;

        if (useRail) {
          return Scaffold(
            body: Row(
              children: <Widget>[
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    key: const Key('adaptive_navigation_rail'),
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: _selectTab,
                    leading: Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 16),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              AppTheme.seedPrimary,
                              Color(0xFF14B8A6),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.exit_to_app_rounded,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    destinations: <NavigationRailDestination>[
                      NavigationRailDestination(
                        icon: _badgedIcon(
                          Icons.home_outlined,
                          showAlertDot: hasEmergency,
                          count: unreadAlerts,
                        ),
                        selectedIcon: _badgedIcon(
                          Icons.home,
                          showAlertDot: hasEmergency,
                        ),
                        label: const Text('Home'),
                      ),
                      NavigationRailDestination(
                        icon: _badgedIcon(
                          Icons.checklist_outlined,
                          count: pendingChecks,
                          badgeColor: AppTheme.seedPrimary,
                        ),
                        selectedIcon: const Icon(Icons.checklist),
                        label: const Text('Prepare'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.health_and_safety_outlined),
                        selectedIcon: Icon(Icons.health_and_safety),
                        label: Text('Respond'),
                      ),
                      const NavigationRailDestination(
                        icon: Icon(Icons.history_edu_outlined),
                        selectedIcon: Icon(Icons.history_edu),
                        label: Text('Decisions'),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: scheme.outlineVariant.withAlpha(110),
                ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: SafeArea(
            top: false,
            bottom: false,
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
              ),
            ),
            child: NavigationBar(
              key: const Key('adaptive_navigation_bar'),
              selectedIndex: _selectedIndex,
              onDestinationSelected: _selectTab,
              destinations: <NavigationDestination>[
                NavigationDestination(
                  icon: _badgedIcon(
                    Icons.home_outlined,
                    showAlertDot: hasEmergency,
                    count: unreadAlerts,
                  ),
                  selectedIcon: _badgedIcon(
                    Icons.home,
                    showAlertDot: hasEmergency,
                  ),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: _badgedIcon(
                    Icons.checklist_outlined,
                    count: pendingChecks,
                    badgeColor: AppTheme.seedPrimary,
                  ),
                  selectedIcon: const Icon(Icons.checklist),
                  label: 'Prepare',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.health_and_safety_outlined),
                  selectedIcon: Icon(Icons.health_and_safety),
                  label: 'Respond',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.history_edu_outlined),
                  selectedIcon: Icon(Icons.history_edu),
                  label: 'Decisions',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
