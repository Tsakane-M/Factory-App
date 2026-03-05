import 'package:flutter/material.dart';

enum MainTab {
  worker,
  supervisor,
}

class MainBottomNav extends StatelessWidget {
  const MainBottomNav({
    required this.selectedTab,
    required this.onTabSelected,
    super.key,
  });

  final MainTab selectedTab;
  final void Function(MainTab tab) onTabSelected;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    final int currentIndex =
        selectedTab == MainTab.worker ? 0 : 1;

    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      selectedItemColor: Colors.redAccent,
      unselectedItemColor: colorScheme.onSurfaceVariant,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      selectedIconTheme: const IconThemeData(size: 24),
      unselectedIconTheme: const IconThemeData(size: 24),
      showUnselectedLabels: true,
      items: const <BottomNavigationBarItem>[
        BottomNavigationBarItem(
          icon: Icon(Icons.engineering),
          label: 'Worker',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.admin_panel_settings),
          label: 'Supervisor',
        ),
      ],
      onTap: (int index) {
        if (index == currentIndex) {
          return;
        }
        final MainTab tab =
            index == 0 ? MainTab.worker : MainTab.supervisor;
        onTabSelected(tab);
      },
    );
  }
}

