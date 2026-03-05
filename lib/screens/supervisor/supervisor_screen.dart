import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/supervisor/supervisor_bloc.dart';
import '../../bloc/supervisor/supervisor_event.dart';
import '../../bloc/supervisor/supervisor_state.dart';
import '../../models/supervisor_session.dart';
import '../../router/app_router.dart';
import '../../services/supervisor_service.dart';

@RoutePage()
class SupervisorScreen extends StatefulWidget implements AutoRouteWrapper {
  const SupervisorScreen({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    final SupervisorService supervisorService = context
        .read<SupervisorService>();

    return BlocProvider<SupervisorBloc>(
      create: (BuildContext _) {
        final SupervisorBloc bloc = SupervisorBloc(
          supervisorService: supervisorService,
        );
        bloc.add(const SupervisorInitialised());
        return bloc;
      },
      child: this,
    );
  }

  @override
  State<SupervisorScreen> createState() => _SupervisorScreenState();
}

class _SupervisorScreenState extends State<SupervisorScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return BlocBuilder<SupervisorBloc, SupervisorState>(
      builder: (BuildContext context, SupervisorState state) {
        final String? errorMessage = state.errorMessage;
        final bool hasError = errorMessage != null && errorMessage.isNotEmpty;

        return Scaffold(
          backgroundColor: colorScheme.surfaceContainerHighest,
          appBar: AppBar(
            centerTitle: true,
            title: const Text('Supervisor View'),
            actions: <Widget>[
              IconButton(
                onPressed: state.isLoading
                    ? null
                    : () {
                        context.read<SupervisorBloc>().add(
                          const SupervisorRefreshRequested(),
                        );
                      },
                icon: const Icon(Icons.refresh),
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
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Last 24 hours',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.sessions.length} sessions',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  Icons.schedule,
                                  size: 16,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Rolling window',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (hasError)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          errorMessage,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Card(
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: state.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : state.sessions.isEmpty
                          ? Center(
                              child: Text(
                                'No sessions found for the last 24 hours.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(8),
                              itemCount: state.sessions.length,
                              itemBuilder: (BuildContext context, int index) {
                                final SupervisorSessionModel session =
                                    state.sessions[index];
                                final DateTime start =
                                    DateTime.fromMillisecondsSinceEpoch(
                                      session.startTimestampMs,
                                    );
                                final DateTime end =
                                    DateTime.fromMillisecondsSinceEpoch(
                                      session.endTimestampMs,
                                    );
                                final String range =
                                    '${_formatTime(start)} - ${_formatTime(end)}';
                                final String duration = _formatDuration(
                                  session.durationSeconds,
                                );

                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: 4,
                                    horizontal: 4,
                                  ),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor:
                                          colorScheme.primaryContainer,
                                      child: Text(
                                        session.workerId.isEmpty
                                            ? '?'
                                            : session.workerId[0],
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: colorScheme
                                                  .onPrimaryContainer,
                                            ),
                                      ),
                                    ),
                                    title: Text(
                                      session.workerId,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          session.jobId,
                                          style: theme.textTheme.labelMedium
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          range,
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                        ),
                                      ],
                                    ),
                                    onTap: () {
                                      context.router.root.push(
                                        SessionDetailRoute(session: session),
                                      );
                                    },
                                    trailing: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        const Icon(
                                          Icons.timer_outlined,
                                          size: 18,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          duration,
                                          style: theme.textTheme.labelSmall,
                                        ),
                                      ],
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
    );
  }
}

String _formatTime(DateTime value) {
  final String hours = value.hour.toString().padLeft(2, '0');
  final String minutes = value.minute.toString().padLeft(2, '0');
  return '$hours:$minutes';
}

String _formatDuration(int seconds) {
  if (seconds <= 0) {
    return '0m';
  }
  final int minutes = seconds ~/ 60;
  final int hours = minutes ~/ 60;
  final int remainingMinutes = minutes % 60;
  if (hours > 0) {
    return '${hours}h ${remainingMinutes}m';
  }
  return '${minutes}m';
}
