import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/core/api_client.dart';
import 'package:ats_integration_demo/models/ats_provider.dart';

final providersListProvider =
    FutureProvider<List<AtsProviderModel>>((ref) async {
  final api = ref.read(apiClientProvider);
  return api.listProviders();
});
