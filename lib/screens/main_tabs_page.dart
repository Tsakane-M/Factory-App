import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../router/app_router.dart';
import '../widgets/main_bottom_nav.dart';

@RoutePage()
class MainTabsPage extends StatelessWidget {
  const MainTabsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      routes: <PageRouteInfo<dynamic>>[
        const WorkerRoute(),
        const SupervisorPinRoute(),
      ],
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (
        BuildContext context,
        Widget child,
        Animation<double> animation,
      ) {
        final TabsRouter tabsRouter = AutoTabsRouter.of(context);
        final int activeIndex = tabsRouter.activeIndex;
        final Offset begin = activeIndex == 0
            ? const Offset(-1.0, 0.0)
            : const Offset(1.0, 0.0);
        final Animation<Offset> slideAnimation = Tween<Offset>(
          begin: begin,
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeInOutCubic,
        ));

        return SlideTransition(
          position: slideAnimation,
          child: child,
        );
      },
      builder: (BuildContext context, Widget child) {
        final TabsRouter tabsRouter = AutoTabsRouter.of(context);
        final MainTab selectedTab = tabsRouter.activeIndex == 0
            ? MainTab.worker
            : MainTab.supervisor;

        return Scaffold(
          body: child,
          bottomNavigationBar: MainBottomNav(
            selectedTab: selectedTab,
            onTabSelected: (MainTab tab) {
              final int index = tab == MainTab.worker ? 0 : 1;
              tabsRouter.setActiveIndex(index);
            },
          ),
        );
      },
    );
  }
}
