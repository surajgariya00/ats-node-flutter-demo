import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/application.dart';

final jobApplicationsProvider =
    FutureProvider.family<List<ApplicationModel>, String>((ref, jobId) async {
  final api = ref.read(apiClientProvider);
  return api.fetchApplicationsForJob(jobId);
});

final candidateApplicationsProvider =
    FutureProvider.family<List<ApplicationModel>, String>(
        (ref, candidateId) async {
  final api = ref.read(apiClientProvider);
  return api.fetchApplicationsForCandidate(candidateId);
});
