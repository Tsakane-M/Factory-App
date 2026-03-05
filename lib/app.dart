import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'data/local_event_store.dart';
import 'router/app_router.dart';
import 'services/api_client.dart';
import 'services/device_id_service.dart';
import 'services/job_service.dart';
import 'services/sync_service.dart';
import 'services/supervisor_service.dart';

class AssignmentApp extends StatelessWidget {
  const AssignmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LocalEventStore>(
          create: (BuildContext context) => LocalEventStore(),
        ),
        Provider<DeviceIdService>(
          create: (BuildContext context) => DeviceIdService(),
        ),
        Provider<JobService>(
          create: (BuildContext context) =>
              JobService(ApiClient(createDio())),
        ),
        ProxyProvider2<LocalEventStore, DeviceIdService, SyncService>(
          update: (
            BuildContext context,
            LocalEventStore localStore,
            DeviceIdService deviceIdService,
            SyncService? _,
          ) =>
              SyncService(
            localStore: localStore,
            deviceIdService: deviceIdService,
            apiClient: ApiClient(createDio()),
          ),
        ),
        Provider<SupervisorService>(
          create: (BuildContext context) =>
              SupervisorService(ApiClient(createDio())),
        ),
      ],
      child: MaterialApp.router(
        title: 'Factory Audit',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        routerConfig: _appRouter.config(),
      ),
    );
  }
}

final AppRouter _appRouter = AppRouter();

