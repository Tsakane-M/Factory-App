enum EventType {
  clockIn,
  clockOut,
  transferDevice,
  correction,
}

class EventModel {
  const EventModel({
    required this.id,
    required this.deviceId,
    required this.workerId,
    required this.jobId,
    required this.type,
    required this.timestampMs,
    required this.isSynced,
    this.payload,
  });

  final String id;
  final String deviceId;
  final String workerId;
  final String jobId;
  final EventType type;
  final int timestampMs;
  final bool isSynced;
  final Map<String, Object?>? payload;

  EventModel copyWith({
    bool? isSynced,
  }) {
    return EventModel(
      id: id,
      deviceId: deviceId,
      workerId: workerId,
      jobId: jobId,
      type: type,
      timestampMs: timestampMs,
      isSynced: isSynced ?? this.isSynced,
      payload: payload,
    );
  }
}

EventType eventTypeFromString(String value) {
  if (value == 'CLOCK_IN') {
    return EventType.clockIn;
  }
  if (value == 'CLOCK_OUT') {
    return EventType.clockOut;
  }
  if (value == 'TRANSFER_DEVICE') {
    return EventType.transferDevice;
  }
  return EventType.correction;
}

String eventTypeToString(EventType type) {
  if (type == EventType.clockIn) {
    return 'CLOCK_IN';
  }
  if (type == EventType.clockOut) {
    return 'CLOCK_OUT';
  }
  if (type == EventType.transferDevice) {
    return 'TRANSFER_DEVICE';
  }
  return 'CORRECTION';
}

