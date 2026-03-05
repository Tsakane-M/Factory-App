import '../models/api_responses.dart';
import '../models/job.dart';
import 'api_client.dart';

class JobService {
  JobService(this._client);

  final ApiClient _client;

  Future<List<JobModel>> fetchJobs() async {
    final JobsResponseDto response = await _client.getJobs();
    final List<JobModel> jobs = <JobModel>[];
    for (final Map<String, Object?> item in response.jobs) {
      jobs.add(jobModelFromJson(item));
    }
    return jobs;
  }
}

