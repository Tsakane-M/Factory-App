// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [EventDetailScreen]
class EventDetailRoute extends PageRouteInfo<EventDetailRouteArgs> {
  EventDetailRoute({
    required EventModel event,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         EventDetailRoute.name,
         args: EventDetailRouteArgs(event: event, key: key),
         initialChildren: children,
       );

  static const String name = 'EventDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<EventDetailRouteArgs>();
      return EventDetailScreen(event: args.event, key: args.key);
    },
  );
}

class EventDetailRouteArgs {
  const EventDetailRouteArgs({required this.event, this.key});

  final EventModel event;

  final Key? key;

  @override
  String toString() {
    return 'EventDetailRouteArgs{event: $event, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! EventDetailRouteArgs) return false;
    return event == other.event && key == other.key;
  }

  @override
  int get hashCode => event.hashCode ^ key.hashCode;
}

/// generated route for
/// [MainTabsPage]
class MainTabsRoute extends PageRouteInfo<void> {
  const MainTabsRoute({List<PageRouteInfo>? children})
    : super(MainTabsRoute.name, initialChildren: children);

  static const String name = 'MainTabsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const MainTabsPage();
    },
  );
}

/// generated route for
/// [SessionDetailScreen]
class SessionDetailRoute extends PageRouteInfo<SessionDetailRouteArgs> {
  SessionDetailRoute({
    required SupervisorSessionModel session,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
         SessionDetailRoute.name,
         args: SessionDetailRouteArgs(session: session, key: key),
         initialChildren: children,
       );

  static const String name = 'SessionDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<SessionDetailRouteArgs>();
      return SessionDetailScreen(session: args.session, key: args.key);
    },
  );
}

class SessionDetailRouteArgs {
  const SessionDetailRouteArgs({required this.session, this.key});

  final SupervisorSessionModel session;

  final Key? key;

  @override
  String toString() {
    return 'SessionDetailRouteArgs{session: $session, key: $key}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SessionDetailRouteArgs) return false;
    return session == other.session && key == other.key;
  }

  @override
  int get hashCode => session.hashCode ^ key.hashCode;
}

/// generated route for
/// [SupervisorPinPage]
class SupervisorPinRoute extends PageRouteInfo<void> {
  const SupervisorPinRoute({List<PageRouteInfo>? children})
    : super(SupervisorPinRoute.name, initialChildren: children);

  static const String name = 'SupervisorPinRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SupervisorPinPage();
    },
  );
}

/// generated route for
/// [SupervisorScreen]
class SupervisorRoute extends PageRouteInfo<void> {
  const SupervisorRoute({List<PageRouteInfo>? children})
    : super(SupervisorRoute.name, initialChildren: children);

  static const String name = 'SupervisorRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const SupervisorScreen());
    },
  );
}

/// generated route for
/// [WorkerScreen]
class WorkerRoute extends PageRouteInfo<void> {
  const WorkerRoute({List<PageRouteInfo>? children})
    : super(WorkerRoute.name, initialChildren: children);

  static const String name = 'WorkerRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return WrappedRoute(child: const WorkerScreen());
    },
  );
}
