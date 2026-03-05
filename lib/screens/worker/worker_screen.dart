import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/worker/worker_bloc.dart';
import '../../bloc/worker/worker_event.dart';
import '../../bloc/worker/worker_state.dart';
import '../../data/local_event_store.dart';
import '../../models/event.dart';
import '../../models/job.dart';
import '../../router/app_router.dart';
import '../../services/device_id_service.dart';
import '../../services/job_service.dart';
import '../../services/sync_service.dart';

@RoutePage()
class WorkerScreen extends StatefulWidget implements AutoRouteWrapper {
  const WorkerScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    final LocalEventStore localStore = context.read<LocalEventStore>();
    final DeviceIdService deviceIdService = context.read<DeviceIdService>();
    final JobService jobService = context.read<JobService>();
    final SyncService syncService = context.read<SyncService>();

    return BlocProvider<WorkerBloc>(
      create: (BuildContext _) {
        final WorkerBloc bloc = WorkerBloc(
          localStore: localStore,
          deviceIdService: deviceIdService,
          jobService: jobService,
          syncService: syncService,
        );
        bloc.add(const WorkerInitialised());
        return bloc;
      },
      child: this,
    );
  }

  @override
  State<WorkerScreen> createState() => _WorkerScreenState();
}

class _WorkerScreenState extends State<WorkerScreen> {
  final TextEditingController _workerController = TextEditingController();
  final TextEditingController _jobController = TextEditingController();
  late WorkerBloc _workerBloc;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _workerBloc = context.read<WorkerBloc>();
    _initialiseConnectivity();
  }

  @override
  void dispose() {
    _workerController.dispose();
    _jobController.dispose();
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _initialiseConnectivity() async {
    final Connectivity connectivity = Connectivity();
    final List<ConnectivityResult> initialResults = await connectivity
        .checkConnectivity();
    bool isOnline = false;
    for (final ConnectivityResult result in initialResults) {
      if (result != ConnectivityResult.none) {
        isOnline = true;
        break;
      }
    }
    _workerBloc.add(WorkerConnectivityChanged(isOnline: isOnline));

    _connectivitySubscription = connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      bool onlineNow = false;
      for (final ConnectivityResult result in results) {
        if (result != ConnectivityResult.none) {
          onlineNow = true;
          break;
        }
      }
      _workerBloc.add(WorkerConnectivityChanged(isOnline: onlineNow));
    });
  }

  Future<void> _createEvent(EventType type) async {
    final String workerId = _workerController.text.trim();
    final String jobId = _jobController.text.trim();
    _workerBloc.add(
      WorkerEventCreated(type: type, workerId: workerId, jobId: jobId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<WorkerBloc, WorkerState>(
      listenWhen: (WorkerState previous, WorkerState current) {
        final String? currentMessage = current.errorMessage;
        return currentMessage != null && currentMessage.isNotEmpty;
      },
      listener: (BuildContext context, WorkerState state) {
        final String message = state.errorMessage ?? '';
        if (message.isEmpty) {
          return;
        }
        showDialog<void>(
          context: context,
          builder: (BuildContext dialogContext) {
            final ThemeData theme = Theme.of(dialogContext);
            final ColorScheme colorScheme = theme.colorScheme;
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              backgroundColor: colorScheme.surface,
              titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Row(
                children: <Widget>[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colorScheme.errorContainer,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      color: colorScheme.onErrorContainer,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Action not allowed',
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              content: Text(
                message,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              actionsAlignment: MainAxisAlignment.end,
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      },
      child: BlocBuilder<WorkerBloc, WorkerState>(
        builder: (BuildContext context, WorkerState state) {
          final ThemeData theme = Theme.of(context);
          final ColorScheme colorScheme = theme.colorScheme;
          final String statusText = state.isOnline ? 'Online' : 'Offline';
          final Color statusColor = state.isOnline
              ? Colors.green
              : Colors.redAccent;

          return Scaffold(
            backgroundColor: colorScheme.surfaceContainerHighest,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              centerTitle: true,

              actions: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        statusText,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(width: 16),
                    ],
                  ),
                ),
              ],
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: <Widget>[
                    Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Text(
                              'Current session',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _workerController,
                              decoration: const InputDecoration(
                                labelText: 'Worker ID',
                                prefixIcon: Icon(Icons.badge_outlined),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (state.areJobsLoading)
                              const LinearProgressIndicator()
                            else if (state.jobs.isNotEmpty)
                              DropdownButtonFormField<JobModel>(
                                initialValue: state.selectedJob,
                                isExpanded: true,
                                items: state.jobs
                                    .map(
                                      (JobModel job) =>
                                          DropdownMenuItem<JobModel>(
                                            value: job,
                                            child: Text(
                                              '${job.id} • ${job.name}',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                    )
                                    .toList(),
                                onChanged: (JobModel? value) {
                                  if (value == null) {
                                    return;
                                  }
                                  _workerBloc.add(WorkerJobSelected(value));
                                  _jobController.text = value.id;
                                },
                                decoration: const InputDecoration(
                                  labelText: 'Job',
                                  prefixIcon: Icon(Icons.work_outline),
                                  border: OutlineInputBorder(),
                                ),
                                hint: Text(
                                  'Select a job',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              )
                            else
                              TextField(
                                controller: _jobController,
                                decoration: const InputDecoration(
                                  labelText: 'Job ID',
                                  prefixIcon: Icon(Icons.work_outline),
                                  border: OutlineInputBorder(),
                                ),
                              ),
                            const SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                Expanded(
                                  child: FilledButton(
                                    onPressed: state.isLoading
                                        ? null
                                        : () {
                                            _createEvent(EventType.clockIn);
                                          },
                                    child: const Text('Clock In'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: state.isLoading
                                        ? null
                                        : () {
                                            _createEvent(EventType.clockOut);
                                          },
                                    child: const Text('Clock Out'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: state.isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : ListView.builder(
                                itemCount: state.events.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final EventModel event = state.events[index];
                                  final bool isClockIn =
                                      event.type == EventType.clockIn;
                                  final IconData iconData = isClockIn
                                      ? Icons.login
                                      : Icons.logout;
                                  final Color iconColor = isClockIn
                                      ? Colors.green
                                      : Colors.redAccent;

                                  return Card(
                                    margin: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 4,
                                    ),
                                    child: ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: iconColor.withValues(
                                          alpha: 0.12,
                                        ),
                                        child: Icon(iconData, color: iconColor),
                                      ),
                                      title: Text(
                                        '${event.workerId} • ${event.jobId}',
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      subtitle: Text(
                                        '${eventTypeToString(event.type)} at ${_formatDateTime(event.timestampMs)}',
                                      ),
                                      onTap: () {
                                        context.router.root.push(
                                          EventDetailRoute(event: event),
                                        );
                                      },
                                      trailing: Icon(
                                        event.isSynced
                                            ? Icons.cloud_done
                                            : Icons.cloud_off,
                                        color: event.isSynced
                                            ? Colors.green
                                            : Colors.orange,
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

String _formatDateTime(int timestampMs) {
  final DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final String year = dateTime.year.toString().padLeft(4, '0');
  final String month = dateTime.month.toString().padLeft(2, '0');
  final String day = dateTime.day.toString().padLeft(2, '0');
  final String hours = dateTime.hour.toString().padLeft(2, '0');
  final String minutes = dateTime.minute.toString().padLeft(2, '0');
  final String seconds = dateTime.second.toString().padLeft(2, '0');
  return '$year-$month-$day $hours:$minutes:$seconds';
}
