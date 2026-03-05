class SupervisorSessionModel {
  const SupervisorSessionModel({
    required this.workerId,
    required this.jobId,
    required this.startTimestampMs,
    required this.endTimestampMs,
    required this.durationSeconds,
  });

  final String workerId;
  final String jobId;
  final int startTimestampMs;
  final int endTimestampMs;
  final int durationSeconds;
}

class SupervisorSession {
  const SupervisorSession({
    required this.workerId,
    required this.jobId,
    required this.startTimestampMs,
    required this.endTimestampMs,
    required this.durationSeconds,
  });

  final String workerId;
  final String jobId;
  final int startTimestampMs;
  final int endTimestampMs;
  final int durationSeconds;
}

