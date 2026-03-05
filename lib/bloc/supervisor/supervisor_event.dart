abstract class SupervisorEvent {
  const SupervisorEvent();
}

class SupervisorInitialised extends SupervisorEvent {
  const SupervisorInitialised();
}

class SupervisorRefreshRequested extends SupervisorEvent {
  const SupervisorRefreshRequested();
}

