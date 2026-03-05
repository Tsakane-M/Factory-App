import '../../models/event.dart';
import '../../models/job.dart';

abstract class WorkerEvent {
  const WorkerEvent();
}

class WorkerInitialised extends WorkerEvent {
  const WorkerInitialised();
}

class WorkerJobsRequested extends WorkerEvent {
  const WorkerJobsRequested();
}

class WorkerJobSelected extends WorkerEvent {
  const WorkerJobSelected(this.job);

  final JobModel job;
}

class WorkerEventCreated extends WorkerEvent {
  const WorkerEventCreated({
    required this.type,
    required this.workerId,
    required this.jobId,
  });

  final EventType type;
  final String workerId;
  final String jobId;
}

class WorkerSyncRequested extends WorkerEvent {
  const WorkerSyncRequested();
}

class WorkerConnectivityChanged extends WorkerEvent {
  const WorkerConnectivityChanged({
    required this.isOnline,
  });

  final bool isOnline;
}

