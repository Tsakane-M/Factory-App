import '../models/api_responses.dart';
import '../models/supervisor_session.dart';
import 'api_client.dart';

class SupervisorService {
  SupervisorService(this._client);

  final ApiClient _client;

  Future<List<SupervisorSessionModel>> fetchSessions({
    required int fromMs,
    required int toMs,
  }) async {
    final SessionsResponseDto response =
        await _client.getSessions(fromMs, toMs);
    final List<SupervisorSessionModel> parsed = <SupervisorSessionModel>[];

    for (final Map<String, Object?> item in response.sessions) {
      final String workerId = (item['workerId'] ?? '') as String;
      final String jobId = (item['jobId'] ?? '') as String;
      final int startTimestampMs =
          (item['startTimestampMs'] ?? 0) as int;
      final int endTimestampMs =
          (item['endTimestampMs'] ?? 0) as int;
      final int durationSeconds =
          (item['durationSeconds'] ?? 0) as int;

      parsed.add(
        SupervisorSessionModel(
          workerId: workerId,
          jobId: jobId,
          startTimestampMs: startTimestampMs,
          endTimestampMs: endTimestampMs,
          durationSeconds: durationSeconds,
        ),
      );
    }

    return parsed;
  }

  Future<VerifyPinResponseDto> verifyPin(String pin) async {
    final VerifyPinResponseDto response =
        await _client.verifySupervisorPin(
      <String, Object?>{
        'pin': pin,
      },
    );
    return response;
  }

  Future<bool> isPinConfigured() async {
    final VerifyPinResponseDto response =
        await _client.verifySupervisorPin(
      <String, Object?>{
        'pin': '',
      },
    );
    return response.configured;
  }

  Future<bool> setPin(String pin) async {
    final SetSupervisorPinResponseDto response =
        await _client.setSupervisorPin(
      <String, Object?>{
        'pin': pin,
      },
    );
    return response.success;
  }
}

