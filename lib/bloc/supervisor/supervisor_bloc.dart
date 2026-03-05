import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/supervisor_session.dart';
import '../../services/supervisor_service.dart';
import 'supervisor_event.dart';
import 'supervisor_state.dart';

class SupervisorBloc extends Bloc<SupervisorEvent, SupervisorState> {
  SupervisorBloc({
    required this.supervisorService,
  }) : super(SupervisorState.initial()) {
    on<SupervisorInitialised>(_onInitialised);
    on<SupervisorRefreshRequested>(_onRefreshRequested);
  }

  final SupervisorService supervisorService;

  Future<void> _onInitialised(
    SupervisorInitialised event,
    Emitter<SupervisorState> emit,
  ) async {
    await _loadSessions(emit);
  }

  Future<void> _onRefreshRequested(
    SupervisorRefreshRequested event,
    Emitter<SupervisorState> emit,
  ) async {
    await _loadSessions(emit);
  }

  Future<void> _loadSessions(Emitter<SupervisorState> emit) async {
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
      ),
    );

    try {
      final int nowMs = DateTime.now().millisecondsSinceEpoch;
      final int fromMs = nowMs - 24 * 60 * 60 * 1000;

      final List<SupervisorSessionModel> sessions =
          await supervisorService.fetchSessions(
        fromMs: fromMs,
        toMs: nowMs,
      );

      emit(
        state.copyWith(
          sessions: sessions,
          isLoading: false,
          errorMessage: null,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Failed to load sessions',
        ),
      );
    }
  }
}

