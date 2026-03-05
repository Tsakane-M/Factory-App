import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/api_responses.dart';
import 'api_config.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  @GET('/api/jobs')
  Future<JobsResponseDto> getJobs();

  @POST('/api/sync')
  Future<SyncResponseDto> syncEvents(
    @Body() Map<String, Object?> payload,
  );

  @GET('/api/report/sessions')
  Future<SessionsResponseDto> getSessions(
    @Query('from') int fromMs,
    @Query('to') int toMs,
  );

  @POST('/api/supervisor/pin/verify')
  Future<VerifyPinResponseDto> verifySupervisorPin(
    @Body() Map<String, Object?> payload,
  );

  @POST('/api/supervisor/pin/set')
  Future<SetSupervisorPinResponseDto> setSupervisorPin(
    @Body() Map<String, Object?> payload,
  );
}

Dio createDio() {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  return dio;
}

