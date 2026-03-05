import '../../models/event.dart';
import '../../models/job.dart';

class WorkerState {
  const WorkerState({
    required this.events,
    required this.jobs,
    required this.selectedJob,
    required this.isLoading,
    required this.areJobsLoading,
    required this.isOnline,
    required this.errorMessage,
  });

  final List<EventModel> events;
  final List<JobModel> jobs;
  final JobModel? selectedJob;
  final bool isLoading;
  final bool areJobsLoading;
  final bool isOnline;
  final String? errorMessage;

  factory WorkerState.initial() {
    return WorkerState(
      events: <EventModel>[],
      jobs: <JobModel>[],
      selectedJob: null,
      isLoading: false,
      areJobsLoading: false,
      isOnline: true,
      errorMessage: null,
    );
  }

  WorkerState copyWith({
    List<EventModel>? events,
    List<JobModel>? jobs,
    JobModel? selectedJob,
    bool? isLoading,
    bool? areJobsLoading,
    bool? isOnline,
    String? errorMessage,
  }) {
    return WorkerState(
      events: events ?? this.events,
      jobs: jobs ?? this.jobs,
      selectedJob: selectedJob ?? this.selectedJob,
      isLoading: isLoading ?? this.isLoading,
      areJobsLoading: areJobsLoading ?? this.areJobsLoading,
      isOnline: isOnline ?? this.isOnline,
      errorMessage: errorMessage,
    );
  }
}

