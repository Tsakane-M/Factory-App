import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../models/supervisor_session.dart';
import '../../widgets/detail_row.dart';

@RoutePage()
class SessionDetailScreen extends StatelessWidget {
  const SessionDetailScreen({
    required this.session,
    super.key,
  });

  final SupervisorSessionModel session;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final DateTime start =
        DateTime.fromMillisecondsSinceEpoch(session.startTimestampMs);
    final DateTime end =
        DateTime.fromMillisecondsSinceEpoch(session.endTimestampMs);
    final String startText = _formatDateTime(start);
    final String endText = _formatDateTime(end);
    final String durationText =
        _formatDuration(session.durationSeconds);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session details'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 26,
                        backgroundColor:
                            colorScheme.primaryContainer,
                        child: Text(
                          session.workerId.isEmpty
                              ? '?'
                              : session.workerId[0],
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              session.workerId,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              session.jobId,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      DetailRow(
                        label: 'Start time',
                        value: startText,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'End time',
                        value: endText,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Duration',
                        value: durationText,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Worker ID',
                        value: session.workerId,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Job ID',
                        value: session.jobId,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatDateTime(DateTime value) {
  final String year = value.year.toString().padLeft(4, '0');
  final String month = value.month.toString().padLeft(2, '0');
  final String day = value.day.toString().padLeft(2, '0');
  final String hours = value.hour.toString().padLeft(2, '0');
  final String minutes = value.minute.toString().padLeft(2, '0');
  final String seconds = value.second.toString().padLeft(2, '0');
  return '$year-$month-$day $hours:$minutes:$seconds';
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

