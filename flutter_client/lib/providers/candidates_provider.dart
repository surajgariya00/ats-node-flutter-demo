import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/candidate.dart';

final candidatesProvider =
    AsyncNotifierProvider<CandidatesNotifier, List<CandidateModel>>(
        CandidatesNotifier.new);

class CandidatesNotifier extends AsyncNotifier<List<CandidateModel>> {
  @override
  Future<List<CandidateModel>> build() async => [];

  Future<void> sync() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final api = ref.read(apiClientProvider);
      return api.syncCandidates();
    });
  }
}
