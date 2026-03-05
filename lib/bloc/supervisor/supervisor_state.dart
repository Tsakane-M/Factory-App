import '../../models/supervisor_session.dart';

class SupervisorState {
  const SupervisorState({
    required this.sessions,
    required this.isLoading,
    required this.errorMessage,
  });

  final List<SupervisorSessionModel> sessions;
  final bool isLoading;
  final String? errorMessage;

  factory SupervisorState.initial() {
    return SupervisorState(
      sessions: <SupervisorSessionModel>[],
      isLoading: false,
      errorMessage: null,
    );
  }

  SupervisorState copyWith({
    List<SupervisorSessionModel>? sessions,
    bool? isLoading,
    String? errorMessage,
  }) {
    return SupervisorState(
      sessions: sessions ?? this.sessions,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

