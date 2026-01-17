import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/job.dart';

final jobsProvider =
    AsyncNotifierProvider<JobsNotifier, List<JobModel>>(JobsNotifier.new);

class JobsNotifier extends AsyncNotifier<List<JobModel>> {
  @override
  Future<List<JobModel>> build() async => [];

  Future<void> sync() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(apiClientProvider);
      return api.syncJobs();
    });
  }
}
