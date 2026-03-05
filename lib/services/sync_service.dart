import '../data/local_event_store.dart';
import '../models/api_responses.dart';
import '../models/event.dart';
import 'api_client.dart';
import 'device_id_service.dart';

class SyncService {
  SyncService({
    required this.localStore,
    required this.deviceIdService,
    required this.apiClient,
  });

  final LocalEventStore localStore;
  final DeviceIdService deviceIdService;
  final ApiClient apiClient;

  Future<void> syncNow() async {
    final String deviceId = await deviceIdService.getOrCreateDeviceId();
    final List<EventModel> unsynced = await localStore.getUnsyncedEvents();
    if (unsynced.isEmpty) {
      return;
    }

    final List<Map<String, Object?>> payloadEvents =
        unsynced.map<Map<String, Object?>>(_eventToJson).toList();

    final SyncResponseDto response = await apiClient.syncEvents(
      <String, Object?>{
        'deviceId': deviceId,
        'events': payloadEvents,
      },
    );
    final List<String> syncedIds = <String>[];
    for (final Map<String, Object?> item in response.acceptedEvents) {
      final Object? idValue = item['id'];
      if (idValue is String) {
        syncedIds.add(idValue);
      }
    }
    if (syncedIds.isNotEmpty) {
      await localStore.markEventsSynced(syncedIds);
    }
  }
}

Map<String, Object?> _eventToJson(EventModel event) {
  return <String, Object?>{
    'id': event.id,
    'deviceId': event.deviceId,
    'workerId': event.workerId,
    'jobId': event.jobId,
    'type': eventTypeToString(event.type),
    'timestampMs': event.timestampMs,
    'payload': event.payload,
  };
}

