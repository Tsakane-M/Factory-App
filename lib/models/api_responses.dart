class JobsResponseDto {
  JobsResponseDto({
    required this.jobs,
  });

  final List<Map<String, Object?>> jobs;

  factory JobsResponseDto.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawJobs =
        json['jobs'] as List<Object?>? ?? <Object?>[];
    final List<Map<String, Object?>> parsedJobs = <Map<String, Object?>>[];

    for (final Object? item in rawJobs) {
      if (item is Map<String, Object?>) {
        parsedJobs.add(item);
      }
    }

    return JobsResponseDto(jobs: parsedJobs);
  }

  Map<String, dynamic> toJson() {
    return <String, Object?>{
      'jobs': jobs,
    };
  }
}

class SyncResponseDto {
  SyncResponseDto({
    required this.acceptedEvents,
    required this.corrections,
  });

  final List<Map<String, Object?>> acceptedEvents;
  final List<Map<String, Object?>> corrections;

  factory SyncResponseDto.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawAccepted =
        json['acceptedEvents'] as List<Object?>? ?? <Object?>[];
    final List<Map<String, Object?>> parsedAccepted =
        <Map<String, Object?>>[];

    for (final Object? item in rawAccepted) {
      if (item is Map<String, Object?>) {
        parsedAccepted.add(item);
      }
    }

    final List<Object?> rawCorrections =
        json['corrections'] as List<Object?>? ?? <Object?>[];
    final List<Map<String, Object?>> parsedCorrections =
        <Map<String, Object?>>[];

    for (final Object? item in rawCorrections) {
      if (item is Map<String, Object?>) {
        parsedCorrections.add(item);
      }
    }

    return SyncResponseDto(
      acceptedEvents: parsedAccepted,
      corrections: parsedCorrections,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, Object?>{
      'acceptedEvents': acceptedEvents,
      'corrections': corrections,
    };
  }
}

class SessionsResponseDto {
  SessionsResponseDto({
    required this.sessions,
  });

  final List<Map<String, Object?>> sessions;

  factory SessionsResponseDto.fromJson(Map<String, dynamic> json) {
    final List<Object?> rawSessions =
        json['sessions'] as List<Object?>? ?? <Object?>[];
    final List<Map<String, Object?>> parsedSessions =
        <Map<String, Object?>>[];

    for (final Object? item in rawSessions) {
      if (item is Map<String, Object?>) {
        parsedSessions.add(item);
      }
    }

    return SessionsResponseDto(sessions: parsedSessions);
  }

  Map<String, dynamic> toJson() {
    return <String, Object?>{
      'sessions': sessions,
    };
  }
}

class VerifyPinResponseDto {
  VerifyPinResponseDto({
    required this.valid,
    required this.configured,
  });

  final bool valid;
  final bool configured;

  factory VerifyPinResponseDto.fromJson(Map<String, dynamic> json) {
    final Object? rawValid = json['valid'];
    final bool interpreted =
        rawValid is bool ? rawValid : false;
    final Object? rawConfigured = json['configured'];
    final bool configured =
        rawConfigured is bool ? rawConfigured : true;
    return VerifyPinResponseDto(
      valid: interpreted,
      configured: configured,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, Object?>{
      'valid': valid,
      'configured': configured,
    };
  }
}

class SetSupervisorPinResponseDto {
  SetSupervisorPinResponseDto({
    required this.success,
  });

  final bool success;

  factory SetSupervisorPinResponseDto.fromJson(Map<String, dynamic> json) {
    final Object? rawSuccess = json['success'];
    final bool interpreted =
        rawSuccess is bool ? rawSuccess : false;
    return SetSupervisorPinResponseDto(success: interpreted);
  }

  Map<String, dynamic> toJson() {
    return <String, Object?>{
      'success': success,
    };
  }
}

