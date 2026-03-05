import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/event.dart';
import '../../services/sync_service.dart';
import '../../widgets/detail_row.dart';

@RoutePage()
class EventDetailScreen extends StatelessWidget {
  const EventDetailScreen({
    required this.event,
    super.key,
  });

  final EventModel event;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final String typeLabel = eventTypeToString(event.type);
    final bool isClockIn = event.type == EventType.clockIn;
    final IconData iconData =
        isClockIn ? Icons.login : Icons.logout;
    final Color iconColor =
        isClockIn ? Colors.green : Colors.redAccent;
    final String timestampText = _formatDateTime(event.timestampMs);
    final String syncedLabel =
        event.isSynced ? 'Synced to server' : 'Pending sync';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event details'),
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
                            iconColor.withValues(alpha: 0.12),
                        child: Icon(
                          iconData,
                          color: iconColor,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              typeLabel,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              timestampText,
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
                        label: 'Worker',
                        value: event.workerId,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Job',
                        value: event.jobId,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Device',
                        value: event.deviceId,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Synced status',
                        value: syncedLabel,
                      ),
                      const SizedBox(height: 8),
                      DetailRow(
                        label: 'Event ID',
                        value: event.id,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (!event.isSynced)
                FilledButton.icon(
                  onPressed: () async {
                    final ScaffoldMessengerState messenger =
                        ScaffoldMessenger.of(context);
                    final SyncService syncService =
                        context.read<SyncService>();

                    try {
                      await syncService.syncNow();
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Sync completed successfully.'),
                        ),
                      );
                    } catch (_) {
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Sync failed. Please try again.',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.cloud_sync),
                  label: const Text('Sync now'),
                ),
              const SizedBox(height: 16),
              if (_hasPayload(event.payload))
                Expanded(
                  child: Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'Payload',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: SingleChildScrollView(
                              child: SelectableText(
                                event.payload.toString(),
                                style:
                                    theme.textTheme.bodySmall?.copyWith(
                                  color:
                                      colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

bool _hasPayload(Map<String, Object?>? payload) {
  if (payload == null) {
    return false;
  }
  return payload.isNotEmpty;
}

String _formatDateTime(int timestampMs) {
  final DateTime dateTime =
      DateTime.fromMillisecondsSinceEpoch(timestampMs);
  final String year = dateTime.year.toString().padLeft(4, '0');
  final String month = dateTime.month.toString().padLeft(2, '0');
  final String day = dateTime.day.toString().padLeft(2, '0');
  final String hours = dateTime.hour.toString().padLeft(2, '0');
  final String minutes = dateTime.minute.toString().padLeft(2, '0');
  final String seconds = dateTime.second.toString().padLeft(2, '0');
  return '$year-$month-$day $hours:$minutes:$seconds';
}

