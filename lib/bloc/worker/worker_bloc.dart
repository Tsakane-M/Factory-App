import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/local_event_store.dart';
import '../../models/event.dart';
import '../../models/job.dart';
import '../../services/device_id_service.dart';
import '../../services/job_service.dart';
import '../../services/sync_service.dart';
import 'worker_event.dart';
import 'worker_state.dart';

class WorkerBloc extends Bloc<WorkerEvent, WorkerState> {
  WorkerBloc({
    required this.localStore,
    required this.deviceIdService,
    required this.jobService,
    required this.syncService,
  }) : super(WorkerState.initial()) {
    on<WorkerInitialised>(_onInitialised);
    on<WorkerJobsRequested>(_onJobsRequested);
    on<WorkerJobSelected>(_onJobSelected);
    on<WorkerEventCreated>(_onEventCreated);
    on<WorkerSyncRequested>(_onSyncRequested);
    on<WorkerConnectivityChanged>(_onConnectivityChanged);
  }

  final LocalEventStore localStore;
  final DeviceIdService deviceIdService;
  final JobService jobService;
  final SyncService syncService;

  Future<void> _onInitialised(
    WorkerInitialised event,
    Emitter<WorkerState> emit,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
      ),
    );
    await localStore.init();
    await _refreshEvents(emit);
    await _loadJobs(emit);
    emit(
      state.copyWith(
        isLoading: false,
      ),
    );
  }

  Future<void> _onJobsRequested(
    WorkerJobsRequested event,
    Emitter<WorkerState> emit,
  ) async {
    await _loadJobs(emit);
  }

  void _onJobSelected(
    WorkerJobSelected event,
    Emitter<WorkerState> emit,
  ) {
    emit(
      state.copyWith(
        selectedJob: event.job,
      ),
    );
  }

  Future<void> _onEventCreated(
    WorkerEventCreated event,
    Emitter<WorkerState> emit,
  ) async {
    if (event.workerId.isEmpty || event.jobId.isEmpty) {
      emit(
        state.copyWith(
          errorMessage: 'Worker ID and Job must not be empty.',
        ),
      );
      return;
    }

    if (event.type == EventType.clockIn) {
      final EventModel? lastForWorker =
          _findMostRecentEventForWorker(event.workerId);
      if (lastForWorker != null && lastForWorker.type == EventType.clockIn) {
        emit(
          state.copyWith(
            errorMessage:
                'You already have an open session. Clock out before clocking in again.',
          ),
        );
        return;
      }

      final EventModel? lastForJobAnyWorker =
          _findMostRecentEventForJob(event.jobId);
      if (lastForJobAnyWorker != null &&
          lastForJobAnyWorker.type == EventType.clockIn &&
          lastForJobAnyWorker.workerId != event.workerId) {
        emit(
          state.copyWith(
            errorMessage:
                'This job is currently in progress by another worker. Ask them to clock out before you clock in.',
          ),
        );
        return;
      }
    }

    if (event.type == EventType.clockOut) {
      final bool hasAnyClockOut =
          _hasAnyClockOutForWorkerAndJob(event.workerId, event.jobId);
      if (hasAnyClockOut) {
        emit(
          state.copyWith(
            errorMessage:
                'You have already clocked out for this job. Start a new job to clock in again.',
          ),
        );
        return;
      }

      final EventModel? lastForJob = _findMostRecentEventForWorkerAndJob(
        workerId: event.workerId,
        jobId: event.jobId,
      );
      if (lastForJob == null || lastForJob.type != EventType.clockIn) {
        emit(
          state.copyWith(
            errorMessage:
                'You must clock in for this job before you can clock out.',
          ),
        );
        return;
      }
    }
    final String deviceId = await deviceIdService.getOrCreateDeviceId();
    final int timestampMs = DateTime.now().millisecondsSinceEpoch;
    final String id =
        '$deviceId:${event.workerId}:${event.jobId}:$timestampMs:${event.type.toString()}';

    final EventModel model = EventModel(
      id: id,
      deviceId: deviceId,
      workerId: event.workerId,
      jobId: event.jobId,
      type: event.type,
      timestampMs: timestampMs,
      isSynced: false,
      payload: null,
    );

    await localStore.insertEvent(model);
    await _refreshEvents(emit);
    if (state.isOnline) {
      try {
        await syncService.syncNow();
        await _refreshEvents(emit);
      } catch (_) {
        // Ignore sync errors here; connectivity handler will retry.
      }
    }
  }

  Future<void> _onSyncRequested(
    WorkerSyncRequested event,
    Emitter<WorkerState> emit,
  ) async {
    await syncService.syncNow();
    await _refreshEvents(emit);
  }

  Future<void> _refreshEvents(Emitter<WorkerState> emit) async {
    final List<EventModel> events = await localStore.getAllEvents();
    emit(
      state.copyWith(
        events: events,
      ),
    );
  }

  Future<void> _onConnectivityChanged(
    WorkerConnectivityChanged event,
    Emitter<WorkerState> emit,
  ) async {
    final bool nowOnline = event.isOnline;

    emit(
      state.copyWith(
        isOnline: nowOnline,
      ),
    );

    if (nowOnline) {
      try {
        await syncService.syncNow();
        await _refreshEvents(emit);
        await _loadJobs(emit);
      } catch (_) {
        // Ignore sync errors here; user will remain offline in effect.
      }
    }
  }

  Future<void> _loadJobs(Emitter<WorkerState> emit) async {
    emit(
      state.copyWith(
        areJobsLoading: true,
      ),
    );
    try {
      final List<JobModel> jobs = await jobService.fetchJobs();
      JobModel? selectedJob;

      if (jobs.isNotEmpty && state.selectedJob != null) {
        final String selectedId = state.selectedJob!.id;
        for (final JobModel job in jobs) {
          if (job.id == selectedId) {
            selectedJob = job;
            break;
          }
        }
      }

      emit(
        state.copyWith(
          jobs: jobs,
          selectedJob: selectedJob,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          jobs: <JobModel>[],
          selectedJob: null,
        ),
      );
    } finally {
      emit(
        state.copyWith(
          areJobsLoading: false,
        ),
      );
    }
  }

  bool _hasAnyClockOutForWorkerAndJob(String workerId, String jobId) {
    for (final EventModel event in state.events) {
      if (event.workerId == workerId &&
          event.jobId == jobId &&
          event.type == EventType.clockOut) {
        return true;
      }
    }
    return false;
  }

  EventModel? _findMostRecentEventForWorker(String workerId) {
    for (final EventModel event in state.events) {
      if (event.workerId == workerId) {
        return event;
      }
    }
    return null;
  }

  EventModel? _findMostRecentEventForWorkerAndJob({
    required String workerId,
    required String jobId,
  }) {
    for (final EventModel event in state.events) {
      if (event.workerId == workerId && event.jobId == jobId) {
        return event;
      }
    }
    return null;
  }

  EventModel? _findMostRecentEventForJob(String jobId) {
    for (final EventModel event in state.events) {
      if (event.jobId == jobId) {
        return event;
      }
    }
    return null;
  }
}

