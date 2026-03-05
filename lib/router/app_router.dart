import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import '../models/event.dart';
import '../models/supervisor_session.dart';
import '../screens/main_tabs_page.dart';
import '../screens/supervisor/session_detail_screen.dart';
import '../screens/supervisor/supervisor_pin_page.dart';
import '../screens/supervisor/supervisor_screen.dart';
import '../screens/worker/event_detail_screen.dart';
import '../screens/worker/worker_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
        AutoRoute(
          page: MainTabsRoute.page,
          path: '/',
          initial: true,
          children: <AutoRoute>[
            AutoRoute(
              page: WorkerRoute.page,
              path: 'worker',
              initial: true,
            ),
            AutoRoute(
              page: SupervisorPinRoute.page,
              path: 'supervisor-pin',
            ),
          ],
        ),
        AutoRoute(page: SupervisorRoute.page, path: '/supervisor'),
        AutoRoute(page: EventDetailRoute.page, path: '/event-detail'),
        AutoRoute(page: SessionDetailRoute.page, path: '/session-detail'),
      ];
}

